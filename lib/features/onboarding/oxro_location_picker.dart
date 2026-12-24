import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:maplibre_gl/maplibre_gl.dart';
import 'package:url_launcher/url_launcher.dart';

/// A foreground-only restaurant pickup location selector. No background GPS.
class OxroLocationPicker extends StatefulWidget {
  const OxroLocationPicker({super.key, this.latitude, this.longitude,
    required this.onAddress});
  final double? latitude, longitude;
  final void Function(double latitude, double longitude, Map<String, String> fields) onAddress;
  @override
  State<OxroLocationPicker> createState() => _OxroLocationPickerState();
}

class _OxroLocationPickerState extends State<OxroLocationPicker> {
  static const _tileUrl = String.fromEnvironment('OXRO_MAP_TILE_URL',
      defaultValue: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png');
  static const _reverseUrl = String.fromEnvironment('OXRO_REVERSE_GEOCODE_URL',
      defaultValue: 'https://nominatim.openstreetmap.org/reverse');
  static const _agent = 'OXRO-Restaurant-Partner/1.0 (restaurant pickup location)';
  static DateTime? _lastRequest;
  static final _cache = <String, Map<String, String>>{};
  MapLibreMapController? _map;
  late LatLng _center;
  bool _configured = false, _ready = false, _busy = false, _mapFailed = false;
  String _status = 'Tap Use current location, or move the map and select the pin.';
  double? _accuracy;
  late final String _style = jsonEncode({
    'version': 8,
    'sources': {'osm': {'type': 'raster', 'tiles': [_tileUrl], 'tileSize': 256,
      'maxzoom': 19, 'attribution': '© OpenStreetMap contributors'}},
    'layers': [{'id': 'osm', 'type': 'raster', 'source': 'osm'}],
  });
  bool get _supported => kIsWeb || defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS;

  @override
  void initState() {
    super.initState();
    // India overview is only a starting camera, not a detected location.
    _center = LatLng(widget.latitude ?? 20.5937, widget.longitude ?? 78.9629);
    unawaited(_configure());
  }

  Future<void> _configure() async {
    if (!_supported) return;
    try {
      if (!kIsWeb) await setHttpHeaders({'User-Agent': _agent});
      if (mounted) setState(() => _configured = true);
    } catch (_) {
      if (mounted) setState(() { _mapFailed = true; _status = 'Map could not initialize. You can still enter your address manually.'; });
    }
  }

  Future<void> _gps() async {
    if (_busy) return;
    setState(() { _busy = true; _status = 'Finding your current location…'; });
    try {
      if (!kIsWeb) {
        if (!await Geolocator.isLocationServiceEnabled()) {
          throw StateError('Turn on device location/GPS, then try again.');
        }
        var permission = await Geolocator.checkPermission();
        if (permission == LocationPermission.denied) permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
          throw StateError('Location permission denied. Allow precise location in device settings, or enter the address manually.');
        }
      }
      final position = await Geolocator.getCurrentPosition(locationSettings:
        const LocationSettings(accuracy: LocationAccuracy.high, timeLimit: Duration(seconds: 25)));
      if (!mounted) return;
      _accuracy = position.accuracy;
      final target = LatLng(position.latitude, position.longitude);
      await _select(target, moveCamera: true);
    } on StateError catch (e) {
      if (mounted) setState(() => _status = e.message.toString());
    } on TimeoutException {
      if (mounted) setState(() => _status = 'GPS timed out. Try again outdoors or choose the location on the map.');
    } catch (_) {
      if (mounted) setState(() => _status = 'Could not obtain your location. Check GPS and permission, or enter the address manually.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _chooseCenter() async {
    if (_busy || !_ready) return;
    final target = _map?.cameraPosition?.target ?? _center;
    setState(() { _busy = true; _accuracy = null; });
    try { await _select(target); }
    finally { if (mounted) setState(() => _busy = false); }
  }

  Future<void> _select(LatLng target, {bool moveCamera = false}) async {
    if (!mounted) return;
    setState(() { _center = target; _status = 'Finding the address for this point…'; });
    if (moveCamera && _ready) {
      try { await _map?.animateCamera(CameraUpdate.newLatLngZoom(target, 18)); } catch (_) {}
    }
    if (!mounted) return;
    try {
      final fields = await _lookup(target);
      if (!mounted) return;
      widget.onAddress(target.latitude, target.longitude, fields);
      setState(() => _status = 'Address filled. Check the building/shop number and correct any missing details.');
    } catch (_) {
      if (!mounted) return;
      // Keep the selected GPS point even when the lookup is unavailable.
      widget.onAddress(target.latitude, target.longitude, const {});
      setState(() => _status = 'Location selected, but address lookup failed. Please enter the correct address manually.');
    }
  }

  Future<Map<String, String>> _lookup(LatLng target) async {
    final key = '${target.latitude.toStringAsFixed(6)},${target.longitude.toStringAsFixed(6)}';
    if (_cache.containsKey(key)) return _cache[key]!;
    // Public Nominatim: one explicit user-requested lookup, no autocomplete,
    // local caching and at least one second between requests in this app instance.
    final last = _lastRequest;
    if (last != null) {
      final elapsed = DateTime.now().difference(last);
      if (elapsed < const Duration(milliseconds: 1100)) {
        await Future<void>.delayed(const Duration(milliseconds: 1100) - elapsed);
      }
    }
    if (!mounted) throw StateError('Location page closed');
    _lastRequest = DateTime.now();
    final base = Uri.parse(_reverseUrl);
    final uri = base.replace(queryParameters: {...base.queryParameters,
      'format': 'jsonv2', 'lat': '${target.latitude}', 'lon': '${target.longitude}',
      'zoom': '18', 'addressdetails': '1', 'accept-language': 'en'});
    final response = await http.get(uri, headers: { 'Accept': 'application/json',
      if (!kIsWeb) 'User-Agent': _agent }).timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) throw StateError('Address lookup unavailable');
    final result = jsonDecode(response.body) as Map<String, dynamic>;
    final address = result['address'];
    if (address is! Map) throw StateError('No mapped address');
    String first(List<String> names) {
      for (final name in names) { final value = address[name]?.toString().trim() ?? ''; if (value.isNotEmpty) return value; }
      return '';
    }
    final area = first(['neighbourhood','suburb','quarter','residential','city_district','hamlet']);
    final road = first(['road','pedestrian','residential','footway','path']);
    final city = first(['city','town','village','municipality','city_district','county']);
    final shop = [first(['house_number']), first(['building','shop','restaurant'])].where((v)=>v.isNotEmpty).toSet().join(', ');
    final fields = <String,String>{
      'shop': shop,
      'street': [road,area].where((v)=>v.isNotEmpty).toSet().join(', '),
      'city': city,
      'pin': first(['postcode']),
      'area': area,
      'district': first(['state_district','county','district']),
    };
    if (fields['street']!.isEmpty) fields['street'] = result['display_name']?.toString() ?? '';
    if (_cache.length >= 64) _cache.remove(_cache.keys.first);
    _cache[key] = fields;
    return fields;
  }

  @override
  Widget build(BuildContext context) {
    const ink = Color(0xFF071230);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      ClipRRect(borderRadius: BorderRadius.circular(16), child: SizedBox(height: 240,
        child: _configured ? Stack(alignment: Alignment.center, children: [
          Positioned.fill(child: MapLibreMap(
            initialCameraPosition: CameraPosition(target: _center, zoom: widget.latitude == null ? 4.5 : 18),
            styleString: _style,
            compassEnabled: false, rotateGesturesEnabled: false, tiltGesturesEnabled: false,
            trackCameraPosition: true,
            gestureRecognizers: <Factory<OneSequenceGestureRecognizer>>{
              Factory<OneSequenceGestureRecognizer>(() => EagerGestureRecognizer()),
            },
            onMapCreated: (controller) => _map = controller,
            onStyleLoadedCallback: () {
              if (mounted) setState(() => _ready = true);
              final controller = _map;
              if (mounted && _accuracy != null && controller != null) {
                unawaited(controller.animateCamera(CameraUpdate.newLatLngZoom(_center, 18)).then<void>((_) {}, onError: (Object _) {}));
              }
            },
            onCameraMove: (position) { if (!_busy) _center = position.target; },
          )),
          if (_ready) IgnorePointer(child: Transform.translate(offset: const Offset(0,-19), child: const Icon(Icons.location_on, size: 40, color: Color(0xFFFF6A00), shadows: [Shadow(color: Colors.black38, blurRadius: 5)]))),
          if (!_ready) const IgnorePointer(child: CircularProgressIndicator()),
          // Always visible OSM attribution, independent of native map controls.
          Positioned(left: 6, bottom: 5, child: IgnorePointer(child: Container(padding: const EdgeInsets.symmetric(horizontal: 5,vertical: 3), color: Colors.white, child: const Text('© OpenStreetMap contributors',style: TextStyle(fontSize: 10,color: ink))))),
        ]) : ColoredBox(color: const Color(0xFFF3F2FF), child: Center(child: Text(_mapFailed ? 'Map unavailable — manual address entry is still available.' : _supported ? 'Preparing map…' : 'Map preview is available on Android, iOS and Chrome.',textAlign: TextAlign.center,style: const TextStyle(color: ink))))),
      ),
      Align(alignment: Alignment.centerRight, child: TextButton(onPressed: () async {
        try { await launchUrl(Uri.parse('https://www.openstreetmap.org/copyright')); } catch (_) {}
      }, child: const Text('Map data: OpenStreetMap', style: TextStyle(fontSize: 11)))),
      FilledButton.icon(onPressed: _busy ? null : _gps, style: FilledButton.styleFrom(backgroundColor: const Color(0xFF0A2463)), icon: const Icon(Icons.my_location), label: const Text('Use current location')),
      OutlinedButton.icon(onPressed: _busy || !_ready ? null : _chooseCenter, icon: const Icon(Icons.location_on_outlined), label: const Text('Use selected map pin')),
      if (_busy) const LinearProgressIndicator(),
      const SizedBox(height: 6),
      Text(_status, style: const TextStyle(fontSize: 12,color: ink)),
      if (_accuracy != null) Text('GPS accuracy: approximately ${_accuracy!.round()} m',style: const TextStyle(fontSize: 11,color: ink)),
      const SizedBox(height: 4),
      const Text('Map tiles load for the visible area. When you request an address lookup, the selected coordinates are sent to the address provider. Verify the pickup address before continuing.',style: TextStyle(fontSize: 11,color: Color(0xFF434657))),
    ]);
  }
}

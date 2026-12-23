OXRO Restaurant Partner — Location page replacement

BASE: OXRO_Email_Password_Login_Replacement.zip applied to the existing Restaurant Partner project, with the previous onboarding replacement assets already in place.

Extract this archive into the project root (the folder containing pubspec.yaml), preserving paths. Only the changed Dart files, pubspec and relevant platform files are included. No image changes.

Run:
  flutter pub get
  flutter run -d chrome
or run on a GPS-enabled Android/iOS phone. Stop the current app and do a full restart after adding native plugins (hot reload is insufficient).

MapLibre GL 0.28.1 requires Flutter 3.44+, Dart 3.12+, JDK 21 for Android builds, Android API 24+, iOS 15.5+, and a WebGL2-capable browser. Web needs no index.html changes with this version. Browser location requires localhost or HTTPS and permission. Android/iOS manifest and deployment settings are included based on the originally supplied project; preserve any other platform changes you've made locally. iOS needs Swift Package Manager enabled for the selected MapLibre release.

Use current location -> allow foreground/precise location -> map centers and address lookup fills shop/building, street, city, PIN and area/district when available. Pan/zoom until the orange center pin is on the desired pickup point, then tap Use selected map pin. All fields remain editable. Confirm Location saves the existing verification draft, including pickupLatitude and pickupLongitude in setupDetails, then opens the existing Hours screen. Demo Next/Confirm rules and previous email/password login are unchanged. The map starts at an India overview if no saved pickup location exists; this is not a GPS fix.

This is a demo/small-scale implementation, using OpenStreetMap public raster tiles and Nominatim reverse geocoding. Internet required. Location accuracy depends on the device and OSM address coverage; shop/floor details may require manual entry. Public OSM/Nominatim services have usage limits and no SLA; production apps should use a suitable hosted or self-hosted service/proxy with provider-wide rate limiting/caching and privacy controls. No autocomplete, background tracking, or bulk requests. Native request User-Agent identifies the app; browser requests use browser Referer. Do not use public endpoints to send confidential/personal addresses. For production, configure your own endpoints via --dart-define=OXRO_MAP_TILE_URL=... and --dart-define=OXRO_REVERSE_GEOCODE_URL=... (Nominatim-compatible response). Attribution must match your configured provider. URLs and attribution remain visible for OSM data. Docs: https://operations.osmfoundation.org/policies/tiles/ and https://operations.osmfoundation.org/policies/nominatim/.

Validation: asset references unchanged, XML/plist and pubspec parsed, Dart delimiter checks and ZIP integrity checked. Flutter/Dart SDK and actual GPS device are not available in this environment: compilation, native plugin resolution and live map/address testing have not been performed. Coordinate persistence is in existing local draft only; backend delivery location submission is not added.

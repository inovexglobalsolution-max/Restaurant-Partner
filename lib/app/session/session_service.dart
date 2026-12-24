import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class SessionService {
  SessionService._();

  static const String _tokenKey = 'partner_access_token';
  static const String _restaurantIdKey = 'partner_restaurant_id';
  static const String _partnerKey = 'partner_profile';
  static const String _serviceTypeKey = 'partner_service_type';

  static Future<bool> hasActiveSession() async {
    return (await token()) != null;
  }

  static Future<String?> token() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString(_tokenKey);
      return (token != null && token.isNotEmpty) ? token : null;
    } catch (_) {
      return null;
    }
  }

  static Future<Map<String, dynamic>?> partner() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_partnerKey);
      if (raw == null || raw.isEmpty) return null;
      final decoded = jsonDecode(raw);
      return decoded is Map<String, dynamic> ? decoded : null;
    } catch (_) {
      return null;
    }
  }

  static Future<void> savePartner(Map<String, dynamic> partner) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_partnerKey, jsonEncode(partner));
    } catch (_) {}
  }

  static Future<String?> serviceType() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(_serviceTypeKey);
      if (saved != null && saved.isNotEmpty) return saved;
      final savedPartner = await partner();
      final fromProfile = savedPartner?['serviceType'] as String?;
      return (fromProfile != null && fromProfile.isNotEmpty)
          ? fromProfile
          : null;
    } catch (_) {
      return null;
    }
  }

  static Future<void> saveServiceType(String serviceType) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_serviceTypeKey, serviceType);
      final savedPartner = await partner();
      if (savedPartner != null) {
        await prefs.setString(
          _partnerKey,
          jsonEncode({...savedPartner, 'serviceType': serviceType}),
        );
      }
    } catch (_) {}
  }

  static Future<void> saveSession({
    required String token,
    String? restaurantId,
    Map<String, dynamic>? partner,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_tokenKey, token);
      if (restaurantId != null) {
        await prefs.setString(_restaurantIdKey, restaurantId);
      }
      if (partner != null) {
        await prefs.setString(_partnerKey, jsonEncode(partner));
      }
    } catch (_) {}
  }

  static Future<void> clearSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_tokenKey);
      await prefs.remove(_restaurantIdKey);
      await prefs.remove(_partnerKey);
      await prefs.remove(_serviceTypeKey);
    } catch (_) {}
  }
}

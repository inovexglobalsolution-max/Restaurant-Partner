import 'package:google_sign_in/google_sign_in.dart';

import '../../../app/api/partner_api.dart';
import 'auth_repository.dart';

class GoogleSignupRequiredException implements Exception {
  GoogleSignupRequiredException({required this.email, this.name});

  final String email;
  final String? name;

  @override
  String toString() => 'Complete signup to continue with this Google account';
}

class RealAuthRepository implements AuthRepository {
  const RealAuthRepository();

  static const String _googleServerClientId = String.fromEnvironment(
    'GOOGLE_SERVER_CLIENT_ID',
    defaultValue: '',
  );

  static bool get googleConfigured =>
      _googleServerClientId.isNotEmpty &&
      !_googleServerClientId.contains('<paste');

  @override
  Future<void> requestPasswordReset({required String email}) async {
    try {
      await PartnerApi.post('/partner/v1/auth/forgot-password', {'email': email});
    } on PartnerApiException catch (e) {
      throw AuthException(_messageOf(e));
    }
  }

  @override
  Future<void> sendLoginOtp({required String email}) async {
    try {
      await PartnerApi.post('/partner/v1/auth/login/send-otp', {
        'email': email,
      });
    } on PartnerApiException catch (e) {
      throw AuthException(_messageOf(e));
    }
  }

  @override
  Future<({String token, Map<String, dynamic> partner})> verifyLoginOtp({
    required String email,
    required String otp,
  }) async {
    try {
      final res = await PartnerApi.post('/partner/v1/auth/login/verify-otp', {
        'email': email,
        'token': otp,
      });
      return _toSession(res.body);
    } on PartnerApiException catch (e) {
      throw AuthException(_messageOf(e));
    }
  }

  @override
  Future<void> register({
    required String name,
    required String email,
    required String restaurantName,
    required String phone,
    required String city,
  }) async {
    try {
      await PartnerApi.post('/partner/v1/auth/register', {
        'name': name,
        'email': email,
        'restaurantName': restaurantName,
        'phone': phone,
        'city': city,
      });
    } on PartnerApiException catch (e) {
      throw AuthException(_messageOf(e));
    }
  }

  @override
  Future<void> verifySignupOtp({
    required String email,
    required String otp,
  }) async {
    try {
      await PartnerApi.post('/partner/v1/auth/signup/verify-otp', {
        'email': email,
        'token': otp,
      });
    } on PartnerApiException catch (e) {
      throw AuthException(_messageOf(e));
    }
  }

  @override
  Future<({String token, Map<String, dynamic> partner})>
  signInWithGoogle() async {
    if (!googleConfigured) {
      throw AuthException(
        'Google Sign-In is not configured yet. Add Firebase config to enable it.',
      );
    }
    final google = GoogleSignIn(
      scopes: const ['email', 'profile'],
      serverClientId: _googleServerClientId,
    );
    final account = await google.signIn();
    if (account == null) {
      throw AuthException('Google sign-in was cancelled');
    }
    final authentication = await account.authentication;
    final idToken = authentication.idToken;
    if (idToken == null || idToken.isEmpty) {
      throw AuthException('Google did not return an ID token');
    }
    try {
      final res = await PartnerApi.post('/partner/v1/auth/google', {
        'idToken': idToken,
      });
      if (res.body['needsSignup'] == true) {
        final prefill = res.body['prefill'];
        final prefillMap = prefill is Map<String, dynamic> ? prefill : const {};
        throw GoogleSignupRequiredException(
          email: (prefillMap['email'] ?? account.email) as String,
          name: (prefillMap['name'] ?? account.displayName) as String?,
        );
      }
      return _toSession(res.body);
    } on PartnerApiException catch (e) {
      throw AuthException(_messageOf(e));
    }
  }

  @override
  Future<Map<String, dynamic>> fetchMe() async {
    try {
      final res = await PartnerApi.get('/partner/v1/auth/me');
      final partner = res.body['partner'];
      if (partner is Map<String, dynamic>) return partner;
      throw AuthException('Unexpected server response');
    } on PartnerApiException catch (e) {
      throw AuthException(_messageOf(e));
    }
  }

  ({String token, Map<String, dynamic> partner}) _toSession(
    Map<String, dynamic> body,
  ) {
    final token = body['token'] as String?;
    final partner = body['partner'];
    if (token == null || partner is! Map<String, dynamic>) {
      throw AuthException('Unexpected server response');
    }
    return (token: token, partner: partner);
  }
}

String _messageOf(PartnerApiException e) {
  final msg = e.message.trim();
  if (msg.isEmpty || msg == 'Internal Server Error') {
    return 'Something went wrong. Please try again.';
  }
  return msg;
}

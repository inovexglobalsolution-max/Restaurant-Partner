import '../../../app/session/session_service.dart';
import 'auth_repository.dart';

class MockAuthRepository implements AuthRepository {
  const MockAuthRepository();

  static const Map<String, dynamic> _mockPartner = {
    'id': 'ptr_mock',
    'name': 'Ravi Sharma',
    'email': 'owner@restobite.in',
    'restaurantName': 'Royal Kitchens',
    'phone': '9876543210',
    'city': 'Chennai',
    'emailVerified': true,
  };

  @override
  Future<void> requestPasswordReset({required String email}) async {
    await sendLoginOtp(email: email);
  }

  @override
  Future<void> sendLoginOtp({required String email}) async {
    await Future<void>.delayed(const Duration(milliseconds: 350));
  }

  @override
  Future<({String token, Map<String, dynamic> partner})> verifyLoginOtp({
    required String email,
    required String otp,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 350));
    if (otp.length != 6 || int.tryParse(otp) == null) {
      throw AuthException('Enter the 6-digit OTP');
    }
    final partner = {..._mockPartner, 'email': email};
    return (
      token: 'mock_token_${DateTime.now().millisecondsSinceEpoch}',
      partner: partner,
    );
  }

  @override
  Future<void> register({
    required String name,
    required String email,
    required String restaurantName,
    required String phone,
    required String city,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 350));
  }

  @override
  Future<void> verifySignupOtp({
    required String email,
    required String otp,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 350));
    if (otp.length != 6 || int.tryParse(otp) == null) {
      throw AuthException('Enter the 6-digit OTP');
    }
  }

  @override
  Future<({String token, Map<String, dynamic> partner})>
  signInWithGoogle() async {
    throw AuthException(
      'Google Sign-In is not configured yet. Rebuild with scripts/run_android_google.ps1 to pass GOOGLE_SERVER_CLIENT_ID.',
    );
  }

  @override
  Future<Map<String, dynamic>> fetchMe() async {
    final cached = await SessionService.partner();
    return cached ?? Map<String, dynamic>.from(_mockPartner);
  }
}

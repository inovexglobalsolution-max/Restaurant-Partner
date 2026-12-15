class AuthException implements Exception {
  AuthException(this.message);

  final String message;

  @override
  String toString() => message;
}

abstract interface class AuthRepository {
  Future<void> sendLoginOtp({required String email});
  Future<void> requestPasswordReset({required String email});

  Future<({String token, Map<String, dynamic> partner})> verifyLoginOtp({
    required String email,
    required String otp,
  });

  Future<void> register({
    required String name,
    required String email,
    required String restaurantName,
    required String phone,
    required String city,
  });

  Future<void> verifySignupOtp({required String email, required String otp});

  Future<({String token, Map<String, dynamic> partner})> signInWithGoogle();

  Future<Map<String, dynamic>> fetchMe();
}

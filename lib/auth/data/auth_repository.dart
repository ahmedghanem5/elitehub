class AuthRepository {
  // لوجين تجريبي: admin / 123456
  Future<void> loginAdmin({
    required String username,
    required String password,
  }) async {
    await Future.delayed(const Duration(milliseconds: 800));

    if (username == 'admin' && password == '123456') {
      return;
    } else {
      throw Exception('اسم المستخدم أو كلمة المرور غير صحيحة');
    }
  }

  Future<void> logout() async {
    await Future.delayed(const Duration(milliseconds: 200));
  }
}

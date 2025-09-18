// data/repositories/auth_repository.dart
import 'package:hive/hive.dart';
import 'package:workin/core/services/hive_service.dart';
import 'package:workin/data/models/user_model.dart';

class AuthRepository {
  final Box<UserModel> _usersBox = HiveService.instance.getUsersBox();
  final Box _authBox = HiveService.instance.getAuthBox();

  /// تسجيل الدخول بالإيميل والباسورد (محلي)
  Future<UserModel?> login(String email, String password) async {
    try {
      final user = _usersBox.values.firstWhere(
        (u) => u.email == email && u.password == password,
      );
      await _authBox.put('email', user.email);
      await _authBox.put('userKey', user.key);
      return user;
    } catch (e) {
      return null;
    }
  }

  
  Future<UserModel> register(UserModel user) async {
    if (_usersBox.values.any((u) => u.email == user.email)) {
      throw Exception("An account with this email already exists.");
    }

    final newUser = UserModel(
      uid: DateTime.now().millisecondsSinceEpoch.toString(),
      email: user.email,
      password: user.password,
      userType: user.userType,
      fullName: user.fullName,
      jobTitle: user.jobTitle,
      yearsOfExperience: user.yearsOfExperience,
      cvText: user.cvText,
      monthlyRate: user.monthlyRate,
      hourlyRate: user.hourlyRate,
      companyName: user.companyName,
    );

    await _usersBox.add(newUser);
    await _authBox.put('email', newUser.email);
    await _authBox.put('userKey', newUser.key);
    return newUser;
  }

  
  Future<void> logout() async {
    await _authBox.clear();
  }

  
  Future<UserModel?> getCurrentUser() async {
    final userKey = _authBox.get('userKey');
    if (userKey != null) {
      return _usersBox.get(userKey);
    }
    return null;
  }
}

import 'package:hive/hive.dart';
import '../models/user_model.dart';

class AuthRepository {
  Box<UserModel>? _usersBox;
  Box? _authBox;
  String? _currentUserEmail;

  Future<void> init() async {
    try {
      if (!Hive.isBoxOpen('users')) {
        _usersBox = await Hive.openBox<UserModel>('users');
      } else {
        _usersBox = Hive.box<UserModel>('users');
      }
    } catch (e) {
      await Hive.deleteBoxFromDisk('users');
      _usersBox = await Hive.openBox<UserModel>('users');
    }

    try {
      if (!Hive.isBoxOpen('auth')) {
        _authBox = await Hive.openBox('auth');
      } else {
        _authBox = Hive.box('auth');
      }
    } catch (e) {
      await Hive.deleteBoxFromDisk('auth');
      _authBox = await Hive.openBox('auth');
    }

    await _cleanupInvalidData();
    await _cleanupOldRecords();
    
    if (await isLoggedIn()) {
      final userKey = _authBox!.get('loggedInUser');
      if (userKey != null) {
        final user = _usersBox!.get(userKey);
        _currentUserEmail = user?.email;
      }
    }
  }

  String getUserBoxPrefix() {
    if (_currentUserEmail == null) {
      throw Exception('No user logged in');
    }
    return 'user_${_currentUserEmail!.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '_')}_';
  }

  Future<void> _cleanupInvalidData() async {
    if (_usersBox == null) return;
    
    final invalidKeys = _usersBox!.keys.where((key) {
      final user = _usersBox!.get(key);
      return user == null || user is! UserModel;
    }).toList();

    for (var key in invalidKeys) {
      await _usersBox!.delete(key);
    }
  }

  Future<void> _cleanupOldRecords() async {
    if (_usersBox == null) return;
    
    final sixMonthsAgo = DateTime.now().subtract(const Duration(days: 180));
    final toDeleteKeys = _usersBox!.keys.where((key) {
      final user = _usersBox!.get(key);
      return user?.createdAt.isBefore(sixMonthsAgo) ?? false;
    }).toList();

    for (var key in toDeleteKeys) {
      await _usersBox!.delete(key);
    }
  }

  Future<bool> isEmailExists(String email) async {
    if (_usersBox == null) return false;
    return _usersBox!.values.any((user) => user.email == email);
  }

  Future<bool> isUsernameExists(String username) async {
    if (_usersBox == null) return false;
    return _usersBox!.values.any((user) => user.username == username);
  }

  Future<void> updateUser(UserModel user) async {
    if (_usersBox == null || _authBox == null) {
      throw Exception('Repository not initialized');
    }
    
    final userKey = _authBox!.get('loggedInUser');
    if (userKey != null) {
      await _usersBox!.put(userKey, user);
    } else {
      throw Exception('No logged in user');
    }
  }

  Future<void> deleteCurrentUser() async {
    if (_usersBox == null || _authBox == null) {
      throw Exception('Repository not initialized');
    }
    
    final userKey = _authBox!.get('loggedInUser');
    if (userKey != null) {
      await _usersBox!.delete(userKey);
      await logout();
    } else {
      throw Exception('No logged in user');
    }
  }

  Future<bool> register(UserModel user) async {
    if (_usersBox == null) {
      throw Exception('Repository not initialized');
    }
    
    if (_usersBox!.values.any((u) => u.email == user.email)) {
      throw Exception('Email already exists');
    }

    if (_usersBox!.values.any((u) => u.username == user.username)) {
      throw Exception('Username already exists');
    }

    await _usersBox!.add(user);
    return true;
  }

  Future<UserModel?> login(String email, String password) async {
    if (_usersBox == null || _authBox == null) {
      throw Exception('Repository not initialized');
    }
    
    final userKey = _usersBox!.keys.firstWhere((key) {
      final user = _usersBox!.get(key);
      return user?.email == email && user?.password == password;
    }, orElse: () => throw Exception('Invalid credentials'));

    final user = _usersBox!.get(userKey);
    if (user != null) {
      await _authBox!.put('isLoggedIn', true);
      await _authBox!.put('loggedInUser', userKey);
      _currentUserEmail = user.email;
      return user;
    }
    throw Exception('User not found');
  }

  Future<void> logout() async {
    if (_authBox == null) {
      throw Exception('Repository not initialized');
    }
    
    _currentUserEmail = null;
    await _authBox!.put('isLoggedIn', false);
    await _authBox!.delete('loggedInUser');
  }

  Future<bool> isLoggedIn() async {
    if (_authBox == null) return false;
    return _authBox!.get('isLoggedIn', defaultValue: false);
  }

  Future<UserModel?> getCurrentUser() async {
    if (_usersBox == null || _authBox == null) return null;
    
    final userKey = _authBox!.get('loggedInUser');
    if (userKey != null) {
      return _usersBox!.get(userKey);
    }
    return null;
  }
}
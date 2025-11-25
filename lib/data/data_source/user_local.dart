import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/user_model.dart';

abstract class UserLocal {
  List<UserModel> getCachedUsers();
  Future<void> cacheUsers(List<UserModel> users);
}

class UserLocalDataSourceImplementation implements UserLocal {
  final SharedPreferences prefs;

  UserLocalDataSourceImplementation(this.prefs);

  @override
  List<UserModel> getCachedUsers() {
    final raw = prefs.getString('cached_users');
    if (raw == null) return [];
    return (jsonDecode(raw) as List)
        .map((e) => UserModel.fromJson(e))
        .toList();
  }

  @override
  Future<void> cacheUsers(List<UserModel> users) async {
    prefs.setString('cached_users',
        jsonEncode(users.map((e) => e.toJson()).toList()));
  }
}

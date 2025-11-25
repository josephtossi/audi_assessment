import 'package:example_project/data/models/user_model.dart';

abstract class UserRepository {
  Future<List<UserModel>> getUsers(int page);
}
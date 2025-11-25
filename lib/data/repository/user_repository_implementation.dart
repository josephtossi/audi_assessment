import 'package:example_project/data/models/user_model.dart';
import 'package:example_project/data/data_source/user_local.dart';
import 'package:example_project/data/data_source/user_remote.dart';
import 'package:example_project/data/repository/user_repository.dart';

class UserRepositoryImplementation implements UserRepository {
  final UserRemote remoteDataStructure;
  final UserLocal localDataStructure;

  UserRepositoryImplementation(
      this.remoteDataStructure, this.localDataStructure);

  @override
  Future<List<UserModel>> getUsers(int page) async {
    try {
      final users = await remoteDataStructure.getUsers(page);
      if (page == 1) await localDataStructure.cacheUsers(users);
      return users;
    } catch (e) {
      // fallback to cache on error
      if (page == 1) return localDataStructure.getCachedUsers();
      rethrow;
    }
  }
}

import 'package:dio/dio.dart';
import '../models/user_model.dart';

abstract class UserRemote {
  Future<List<UserModel>> getUsers(int page);
}

class UserRemoteDataSourceImplementation implements UserRemote {
  final Dio dio;

  UserRemoteDataSourceImplementation(this.dio);

  @override
  Future<List<UserModel>> getUsers(int page) async {
    final response =
    await dio.get('/users', queryParameters: {"page": page, "per_page": 10});

    return (response.data['data'] as List)
        .map((json) => UserModel.fromJson(json))
        .toList();
  }
}

import 'package:example_project/data/repository/user_repository.dart';
import 'package:example_project/services/dio_client.dart';
import 'package:get_it/get_it.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/data_source/user_remote.dart';
import '../data/data_source/user_local.dart';
import '../data/repository/user_repository_implementation.dart';

final getItInstance = GetIt.instance;

Future<void> initServiceLocator() async {
  /// dioClient
  getItInstance.registerLazySingleton<DioClient>(
      () => DioClient("https://reqres.in/api"));
  getItInstance
      .registerLazySingleton<Dio>(() => getItInstance<DioClient>().dio);

  /// shared preferences
  final prefs = await SharedPreferences.getInstance();
  getItInstance.registerLazySingleton<SharedPreferences>(() => prefs);

  /// data sources
  getItInstance.registerLazySingleton<UserRemote>(
      () => UserRemoteDataSourceImplementation(getItInstance<Dio>()));
  getItInstance.registerLazySingleton<UserLocal>(() =>
      UserLocalDataSourceImplementation(getItInstance<SharedPreferences>()));

  /// Repository
  getItInstance
      .registerLazySingleton<UserRepository>(() => UserRepositoryImplementation(
            getItInstance<UserRemote>(),
            getItInstance<UserLocal>(),
          ));
}

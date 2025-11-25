import 'package:dio/dio.dart';
import 'package:example_project/error_handle/app_exception.dart';

class DioClient {
  final Dio dio;

  DioClient(String baseUrl)
      : dio = Dio(
          BaseOptions(
            baseUrl: baseUrl,
            connectTimeout: const Duration(seconds: 10),
            receiveTimeout: const Duration(seconds: 10),
            sendTimeout: const Duration(seconds: 10),
            headers: {
              "Accept": "application/json",
              "Content-Type": "application/json",
              "x-api-key": "reqres-free-v1"
            },
          ),
        ) {
    _addInterceptors();
  }

  void _addInterceptors() {
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          return handler.next(options);
        },
        onResponse: (response, handler) {
          // print('response: ${response.data}');
          return handler.next(response);
        },
        onError: (error, handler) {
          // print('error: $error');
          /// convert dio errors to AppException objects
          handler.reject(_mapDioError(error));
        },
      ),
    );
  }

  DioException _mapDioError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.connectionError:
        return DioException(
          requestOptions: error.requestOptions,
          error: AppException("connection error"),
        );

      case DioExceptionType.receiveTimeout:
        return DioException(
          requestOptions: error.requestOptions,
          error: AppException("server took too long to respond"),
        );

      case DioExceptionType.sendTimeout:
        return DioException(
          requestOptions: error.requestOptions,
          error: AppException("request timeout."),
        );

      case DioExceptionType.badResponse:
        return DioException(
          requestOptions: error.requestOptions,
          error: AppException(
            "server error (${error.response?.statusCode})",
          ),
        );

      default:
        return DioException(
          requestOptions: error.requestOptions,
          error: AppException("Unknown error."),
        );
    }
  }
}

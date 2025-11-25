import 'package:flutter/material.dart';
import 'app_exception.dart';

class ErrorMiddleware {
  static void handle(dynamic error, BuildContext context) {
    final message = error is AppException ? error.message : "something went wrong, we will fix it shortly";

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }
}

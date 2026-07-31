import 'package:dio/dio.dart';

import '../constants/app_strings.dart';

/// Normalised error type surfaced to repositories and the UI.
///
/// Every network failure is converted into an [ApiException] with a
/// user-friendly [message] so screens never have to inspect raw Dio errors.
class ApiException implements Exception {
  ApiException(this.message, {this.statusCode, this.isNetwork = false});

  final String message;
  final int? statusCode;
  final bool isNetwork;

  /// Build an [ApiException] from any thrown error (typically a [DioException]).
  factory ApiException.from(Object error) {
    if (error is ApiException) return error;

    if (error is DioException) {
      switch (error.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
          return ApiException(AppStrings.timeoutError, isNetwork: true);
        case DioExceptionType.connectionError:
          return ApiException(AppStrings.noInternet, isNetwork: true);
        case DioExceptionType.badResponse:
          return _fromResponse(error.response);
        case DioExceptionType.cancel:
          return ApiException('Request cancelled.');
        case DioExceptionType.badCertificate:
        case DioExceptionType.unknown:
          return ApiException(AppStrings.genericError, isNetwork: true);
      }
    }
    return ApiException(AppStrings.genericError);
  }

  static ApiException _fromResponse(Response? response) {
    final status = response?.statusCode;
    // Prefer the server's `message` field from our envelope or WP's error shape.
    final data = response?.data;
    String? message;
    if (data is Map) {
      message = (data['message'] ?? data['data']?['message'])?.toString();
    }
    if (message == null || message.isEmpty) {
      if (status != null && status >= 500) {
        message = AppStrings.serverError;
      } else {
        message = AppStrings.genericError;
      }
    }
    return ApiException(message, statusCode: status);
  }

  @override
  String toString() => 'ApiException($statusCode): $message';
}

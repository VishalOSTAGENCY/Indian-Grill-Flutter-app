import 'package:dio/dio.dart';

import '../config/app_config.dart';
import 'api_exception.dart';
import 'storage_service.dart';

/// Single Dio-backed HTTP client for the whole app.
///
/// Responsibilities:
///   * Attaches the JWT `Authorization: Bearer` header when present.
///   * Unwraps the `{ success, message, data }` envelope used by `ig-app/v1`.
///   * Surfaces pagination headers (X-WP-Total / X-WP-TotalPages) for the
///     keyless WooCommerce catalogue, which returns bare JSON arrays.
///   * Converts every failure into an [ApiException].
class ApiClient {
  ApiClient(this._storage) {
    _dio = Dio(
      BaseOptions(
        connectTimeout: AppConfig.connectTimeout,
        receiveTimeout: AppConfig.receiveTimeout,
        // Treat only <400 as success; we map the rest to ApiException.
        validateStatus: (status) => status != null && status < 400,
        headers: {'Accept': 'application/json'},
      ),
    );

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await _storage.readToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        // Retry transient failures with backoff — GET only. POST is never
        // auto-retried (an order POST must not be duplicated).
        onError: (e, handler) async {
          final req = e.requestOptions;
          final transient = e.type == DioExceptionType.connectionTimeout ||
              e.type == DioExceptionType.receiveTimeout ||
              e.type == DioExceptionType.sendTimeout ||
              e.type == DioExceptionType.connectionError;
          final attempt = (req.extra['retry'] as int?) ?? 0;
          if (transient &&
              req.method.toUpperCase() == 'GET' &&
              attempt < 2) {
            req.extra['retry'] = attempt + 1;
            await Future<void>.delayed(
                Duration(milliseconds: 400 * (attempt + 1)));
            try {
              return handler.resolve(await _dio.fetch(req));
            } catch (err) {
              return handler.next(err is DioException ? err : e);
            }
          }
          handler.next(e);
        },
      ),
    );
  }

  late final Dio _dio;
  final StorageService _storage;

  /// GET returning the unwrapped `data` of an `ig-app/v1` envelope.
  Future<dynamic> getEnvelope(
    String url, {
    Map<String, dynamic>? query,
  }) async {
    try {
      final res = await _dio.get(url, queryParameters: query);
      return _unwrap(res);
    } catch (e) {
      throw ApiException.from(e);
    }
  }

  /// POST returning the unwrapped `data` of an `ig-app/v1` envelope.
  Future<dynamic> postEnvelope(
    String url, {
    Object? body,
  }) async {
    try {
      final res = await _dio.post(url, data: body);
      return _unwrap(res);
    } catch (e) {
      throw ApiException.from(e);
    }
  }

  /// GET a raw response (used by the WooCommerce catalogue which returns
  /// plain arrays + pagination headers rather than the envelope).
  Future<Response<dynamic>> getRaw(
    String url, {
    Map<String, dynamic>? query,
  }) async {
    try {
      return await _dio.get(url, queryParameters: query);
    } catch (e) {
      throw ApiException.from(e);
    }
  }

  /// Validate the envelope and return its `data` field.
  dynamic _unwrap(Response res) {
    final data = res.data;
    if (data is Map) {
      final success = data['success'];
      if (success == false) {
        throw ApiException(
          (data['message'] ?? 'Request failed').toString(),
          statusCode: res.statusCode,
        );
      }
      // Envelope present -> return inner data, else return the map as-is.
      return data.containsKey('data') ? data['data'] : data;
    }
    return data;
  }
}

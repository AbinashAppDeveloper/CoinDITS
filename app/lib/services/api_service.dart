
import 'package:dio/dio.dart';

import 'api_client.dart';
import 'api_exception.dart';

class ApiService {
  final Dio _dio = ApiClient().dio;

  Future<T> _execute<T>({
    required Future<Response<dynamic>> Function() request,
    required T Function(dynamic data) fromJson,
  }) async {
    try {
      final response = await request();

      if (response.statusCode == null ||
          response.statusCode! < 200 ||
          response.statusCode! >= 300) {
        throw ApiException(
          statusCode: response.statusCode,
          message: 'Unexpected server response.',
        );
      }

      return fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    } on FormatException {
      throw const ApiException(
        message: 'Invalid response received from server.',
      );
    } catch (e) {
      rethrow;
    }
  }

  Future<T> get<T>({
    required String path,
    Map<String, dynamic>? queryParams,
    Map<String, dynamic>? headers,
    CancelToken? cancelToken,
    required T Function(dynamic data) fromJson,
  }) {
    return _execute<T>(
      request: () => _dio.get(
        path,
        queryParameters: queryParams,
        cancelToken: cancelToken,
        options: Options(headers: headers),
      ),
      fromJson: fromJson,
    );
  }

  Future<T> post<T>({
    required String path,
    dynamic body,
    Map<String, dynamic>? headers,
    CancelToken? cancelToken,
    required T Function(dynamic data) fromJson,
  }) {
    return _execute<T>(
      request: () => _dio.post(
        path,
        data: body,
        cancelToken: cancelToken,
        options: Options(headers: headers),
      ),
      fromJson: fromJson,
    );
  }

  Future<T> put<T>({
    required String path,
    dynamic body,
    Map<String, dynamic>? headers,
    CancelToken? cancelToken,
    required T Function(dynamic data) fromJson,
  }) {
    return _execute<T>(
      request: () => _dio.put(
        path,
        data: body,
        cancelToken: cancelToken,
        options: Options(headers: headers),
      ),
      fromJson: fromJson,
    );
  }

  Future<T> delete<T>({
    required String path,
    Map<String, dynamic>? headers,
    CancelToken? cancelToken,
    required T Function(dynamic data) fromJson,
  }) {
    return _execute<T>(
      request: () => _dio.delete(
        path,
        cancelToken: cancelToken,
        options: Options(headers: headers),
      ),
      fromJson: fromJson,
    );
  }

  ApiException _handleError(DioException e) {
    final statusCode = e.response?.statusCode;
    final serverMessage = _extractMessage(e.response?.data);

    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return const ApiException(
          message: 'Request timed out. Please try again.',
        );

      case DioExceptionType.connectionError:
        return const ApiException(
          message: 'Unable to connect to the server. Check your internet connection.',
        );

      case DioExceptionType.cancel:
        return const ApiException(
          message: 'Request was cancelled.',
        );

      case DioExceptionType.badCertificate:
        return const ApiException(
          message: 'Secure connection failed.',
        );

      case DioExceptionType.badResponse:
        return ApiException(
          statusCode: statusCode,
          message: serverMessage ?? _getStatusMessage(statusCode),
        );

      case DioExceptionType.unknown:
        return ApiException(
          statusCode: statusCode,
          message: serverMessage ?? 'Something went wrong. Please try again.',
        );
    }
  }

  String _getStatusMessage(int? statusCode) {
    switch (statusCode) {
      case 400:
        return 'Bad request. Please check your request.';
      case 401:
        return 'Unauthorized. Please check your credentials.';
      case 403:
        return 'Access forbidden.';
      case 404:
        return 'The requested resource was not found.';
      case 405:
        return 'This request method is not allowed.';
      case 408:
        return 'Request timeout.';
      case 422:
        return 'Validation failed.';
      case 429:
        return 'Too many requests. Please try again later.';
      case 500:
        return 'Internal server error.';
      case 502:
        return 'Bad gateway.';
      case 503:
        return 'Service is temporarily unavailable.';
      case 504:
        return 'Gateway timeout.';
      default:
        return 'Request failed (${statusCode ?? 'unknown'}).';
    }
  }

  String? _extractMessage(dynamic data) {
    if (data is Map) {
      final message = data['message']?.toString().trim();
      final error = data['error']?.toString().trim();

      if (message != null && message.isNotEmpty) return message;
      if (error != null && error.isNotEmpty) return error;
    }

    if (data is String && data.trim().isNotEmpty) {
      final value = data.trim();

      if (!value.startsWith('<!DOCTYPE html') &&
          !value.startsWith('<html')) {
        return value;
      }
    }

    return null;
  }
}

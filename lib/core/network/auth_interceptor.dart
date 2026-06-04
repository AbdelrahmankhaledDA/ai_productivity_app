import 'package:dio/dio.dart';

typedef AuthTokenResolver = String? Function();

class AuthInterceptor extends Interceptor {
  AuthInterceptor(this._tokenResolver);

  final AuthTokenResolver _tokenResolver;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final token = _tokenResolver();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }
}

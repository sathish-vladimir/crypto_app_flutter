import 'package:dio/dio.dart';

import 'api_baseUrl.dart';

class ApiClient {
  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: ApiBaseUrl.baseUrl,

      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      sendTimeout: const Duration(seconds: 30),

      headers: {
        "Content-Type": "application/json",
        "Accept": "application/json",
      },
    ),
  );

  Future<dynamic> get(String endpoint) async {
    final response = await _dio.get(endpoint);

    print('STATUS: ${response.statusCode}');
    print('DATA TYPE: ${response.data.runtimeType}');
    print('DATA: ${response.data}');

    return response.data;
  }
}
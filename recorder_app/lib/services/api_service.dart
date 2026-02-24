import 'dart:io';
import 'package:dio/dio.dart';
import '../models/recording.dart';

class ApiService {
  final Dio _dio = Dio(BaseOptions(
    connectTimeout: const Duration(seconds: 30),
    receiveTimeout: const Duration(seconds: 60),
  ));

  String baseUrl = 'http://10.0.2.2:8000';

  void setBaseUrl(String url) {
    baseUrl = url.replaceAll(RegExp(r'/$'), '');
  }

  Future<TranscriptResult> uploadAndTranscribe(String filePath) async {
    final file = File(filePath);
    if (!await file.exists()) throw Exception('文件不存在');
    final formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(filePath, filename: file.path.split(RegExp(r'[/\\]')).last),
    });
    final response = await _dio.post<Map<String, dynamic>>(
      '$baseUrl/api/upload',
      data: formData,
      options: Options(responseType: ResponseType.json),
    );
    if (response.statusCode != 200 || response.data == null) {
      throw Exception(response.data?['detail'] ?? '请求失败');
    }
    final d = response.data!;
    return TranscriptResult(
      transcript: d['transcript'] as String? ?? '',
      summary: d['summary'] as String? ?? '',
    );
  }
}

class TranscriptResult {
  final String transcript;
  final String summary;
  TranscriptResult({required this.transcript, required this.summary});
}

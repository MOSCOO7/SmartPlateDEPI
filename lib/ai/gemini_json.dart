import 'dart:convert';

import 'package:dio/dio.dart';

import '../logic/network/api_exceptions.dart';
import 'gemini_meal_parser.dart';

/// Thrown when Gemini's reply can't be used.
const badAiAnswer = ApiException(
  'The AI gave an unexpected answer. Try again.',
);

/// Sends one question to Gemini and returns its JSON reply.
/// Throws [ApiException] (no key, no internet, quota reached...).
///
/// [dio] must be the app's shared client (`apiClientProvider`), because it adds
/// the user's saved API key to Gemini requests.
Future<Map<String, dynamic>> askGeminiJson(
  Dio dio, {
  required String model,
  required String instructions,
  required String input,
  required Map<String, Object> schema,
}) async {
  final Response<Object> response;
  try {
    response = await dio.post<Object>(
      'https://generativelanguage.googleapis.com/v1beta/models/'
      '$model:generateContent',
      data: {
        'systemInstruction': {
          'parts': [
            {'text': instructions},
          ],
        },
        'contents': [
          {
            'role': 'user',
            'parts': [
              {'text': input},
            ],
          },
        ],
        'generationConfig': {
          'responseMimeType': 'application/json',
          'responseJsonSchema': schema,
        },
      },
      // No automatic retry: AuthInterceptor currently fails when a request
      // already has the key header, and reports it as a key problem.
      options: Options(followRedirects: false),
    );
  } on DioException catch (e) {
    throw ApiException.fromDio(e);
  }

  final text = extractGeminiText(response.data);
  if (text == null) throw badAiAnswer;
  try {
    final json = jsonDecode(text);
    if (json is Map<String, dynamic>) return json;
  } on FormatException {
    // Handled below.
  }
  throw badAiAnswer;
}

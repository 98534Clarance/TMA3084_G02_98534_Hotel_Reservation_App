import 'dart:async';

import 'package:firebase_ai/firebase_ai.dart';

import 'ai_service.dart';
import 'with_backoff.dart';

typedef AiTextGenerator = Future<String?> Function(String prompt);

class FirebaseAiService implements AiService {
  FirebaseAiService({
    AiTextGenerator? generateText,
    Duration requestTimeout = const Duration(seconds: 20),
    int rateLimitRetries = 3,
    Duration initialRetryDelay = const Duration(seconds: 1),
  }) : _generateText = generateText,
       _requestTimeout = requestTimeout,
       _rateLimitRetries = rateLimitRetries,
       _initialRetryDelay = initialRetryDelay;

  static const _modelName = 'gemini-3.8-flash';

  final AiTextGenerator? _generateText;
  final Duration _requestTimeout;
  final int _rateLimitRetries;
  final Duration _initialRetryDelay;

  late final _model = FirebaseAI.googleAI().generativeModel(model: _modelName);

  Future<String?> _generateFromFirebase(String prompt) async {
    final response = await _model.generateContent([Content.text(prompt)]);
    return response.text;
  }

  @override
  Future<String> ask(String prompt) async {
    final normalizedPrompt = prompt.trim();
    if (normalizedPrompt.isEmpty) {
      throw const AiException('Enter a question before asking the AI.');
    }

    return withBackoff<String>(
      () async {
        try {
          final generator = _generateText ?? _generateFromFirebase;
          final response = await generator(
            normalizedPrompt,
          ).timeout(_requestTimeout);
          final answer = response?.trim() ?? '';
          if (answer.isEmpty) {
            throw const AiException('The AI returned an empty answer.');
          }
          return answer;
        } on RateLimitException {
          rethrow;
        } on TimeoutException {
          throw const AiException(
            'The AI request timed out. Please try again.',
          );
        } on QuotaExceeded {
          throw const RateLimitException();
        } on AiException {
          rethrow;
        } on FirebaseAIException catch (error) {
          throw AiException(error.message);
        }
      },
      retries: _rateLimitRetries,
      initialDelay: _initialRetryDelay,
    );
  }
}

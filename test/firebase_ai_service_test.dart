import 'dart:async';

import 'package:firebase_ai/firebase_ai.dart' show QuotaExceeded;
import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/ai_service.dart';
import 'package:hotel_reservation_app/firebase_ai_service.dart';
import 'package:hotel_reservation_app/with_backoff.dart';

void main() {
  group('FirebaseAiService', () {
    test('returns a trimmed answer', () async {
      final service = FirebaseAiService(
        generateText: (_) async => '  Answer  ',
      );

      expect(await service.ask('  Question  '), 'Answer');
    });

    test('rejects an empty answer', () async {
      final service = FirebaseAiService(generateText: (_) async => '  ');

      await expectLater(
        service.ask('Question'),
        throwsA(
          isA<AiException>().having(
            (error) => error.message,
            'message',
            'The AI returned an empty answer.',
          ),
        ),
      );
    });

    test('maps quota errors to RateLimitException', () async {
      final service = FirebaseAiService(
        generateText: (_) async =>
            throw QuotaExceeded('The request quota was exceeded.'),
        rateLimitRetries: 0,
      );

      await expectLater(
        service.ask('Question'),
        throwsA(isA<RateLimitException>()),
      );
    });

    test('turns timeouts into a user-facing AiException', () async {
      final neverCompletes = Completer<String?>().future;
      final service = FirebaseAiService(
        generateText: (_) => neverCompletes,
        requestTimeout: const Duration(milliseconds: 5),
        rateLimitRetries: 0,
      );

      await expectLater(
        service.ask('Question'),
        throwsA(
          isA<AiException>().having(
            (error) => error.message,
            'message',
            contains('timed out'),
          ),
        ),
      );
    });
  });

  group('withBackoff', () {
    test('retries rate limits and returns the successful result', () async {
      var attempts = 0;
      final answer = await withBackoff<String>(
        () async {
          attempts++;
          if (attempts < 3) throw const RateLimitException();
          return 'ok';
        },
        retries: 2,
        initialDelay: Duration.zero,
      );

      expect(answer, 'ok');
      expect(attempts, 3);
    });

    test('does not retry non-rate-limit failures', () async {
      var attempts = 0;
      await expectLater(
        withBackoff<void>(() async {
          attempts++;
          throw const AiException('failed');
        }, initialDelay: Duration.zero),
        throwsA(isA<AiException>()),
      );
      expect(attempts, 1);
    });
  });
}

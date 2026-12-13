import 'ai_service.dart';

Future<T> withBackoff<T>(
  Future<T> Function() task, {
  int retries = 3,
  Duration initialDelay = const Duration(seconds: 1),
}) async {
  if (retries < 0) {
    throw ArgumentError.value(retries, 'retries', 'Must not be negative.');
  }
  if (initialDelay.isNegative) {
    throw ArgumentError.value(
      initialDelay,
      'initialDelay',
      'Must not be negative.',
    );
  }

  var delay = initialDelay;
  for (var attempt = 0; ; attempt++) {
    try {
      return await task();
    } on RateLimitException {
      if (attempt >= retries) rethrow;
      await Future<void>.delayed(delay);
      delay = Duration(microseconds: delay.inMicroseconds * 2);
    }
  }
}

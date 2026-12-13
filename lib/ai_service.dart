abstract class AiService {
  Future<String> ask(String prompt);
}

class AiException implements Exception {
  const AiException(this.message);

  final String message;

  @override
  String toString() => message;
}

class RateLimitException extends AiException {
  const RateLimitException()
    : super('Too many requests. Wait a moment and try again.');
}

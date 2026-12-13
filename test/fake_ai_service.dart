import 'package:hotel_reservation_app/ai_service.dart';

class FakeAiService implements AiService {
  FakeAiService(this.handler);

  final Future<String> Function(String prompt) handler;

  @override
  Future<String> ask(String prompt) => handler(prompt);
}

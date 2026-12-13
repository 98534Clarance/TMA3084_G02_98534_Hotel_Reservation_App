import 'package:material_ui/material_ui.dart';
import 'package:hotel_reservation_app/ai_service.dart';

enum _AiStatus { empty, loading, success, error }

class AiScreen extends StatefulWidget {
  const AiScreen({super.key, required this.service});

  final AiService service;

  @override
  State<AiScreen> createState() => _AiScreenState();
}

class _AiScreenState extends State<AiScreen> {
  final _promptController = TextEditingController();
  _AiStatus _status = _AiStatus.empty;
  String? _answer;
  String? _error;

  @override
  void dispose() {
    _promptController.dispose();
    super.dispose();
  }

  void _onPromptChanged(String _) {
    if (_status == _AiStatus.empty || _status == _AiStatus.loading) return;
    setState(() {
      _status = _AiStatus.empty;
      _answer = null;
      _error = null;
    });
  }

  Future<void> _ask() async {
    if (_status == _AiStatus.loading) return;
    final prompt = _promptController.text.trim();
    if (prompt.isEmpty) {
      _fail('Enter a question before asking the AI.');
      return;
    }

    setState(() {
      _status = _AiStatus.loading;
      _answer = null;
      _error = null;
    });

    try {
      final answer = await widget.service.ask(prompt);
      if (!mounted) return;
      setState(() {
        _answer = answer;
        _status = _AiStatus.success;
      });
    } on AiException catch (error) {
      _fail(error.message);
    }
  }

  void _fail(String message) {
    if (!mounted) return;
    setState(() {
      _error = message;
      _status = _AiStatus.error;
    });
  }

  Widget _result() {
    return switch (_status) {
      _AiStatus.empty => const Text('Ask a question to begin.'),
      _AiStatus.loading => const Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(),
          SizedBox(height: 12),
          Text('Thinking...'),
        ],
      ),
      _AiStatus.success => SelectableText(_answer!),
      _AiStatus.error => Text(
        _error!,
        style: TextStyle(color: Theme.of(context).colorScheme.error),
        textAlign: TextAlign.center,
      ),
    };
  }

  String get _buttonLabel => switch (_status) {
    _AiStatus.empty || _AiStatus.success || _AiStatus.loading => 'Ask',
    _AiStatus.error => 'Try again',
  };

  @override
  Widget build(BuildContext context) {
    final isLoading = _status == _AiStatus.loading;

    return Scaffold(
      appBar: AppBar(title: const Text('Ask AI')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              key: const ValueKey('ai-prompt'),
              controller: _promptController,
              decoration: const InputDecoration(
                labelText: 'Your question',
                border: OutlineInputBorder(),
              ),
              readOnly: isLoading,
              minLines: 1,
              maxLines: 4,
              textCapitalization: TextCapitalization.sentences,
              onChanged: _onPromptChanged,
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              key: const ValueKey('ai-ask-button'),
              onPressed: isLoading ? null : _ask,
              icon: Icon(isLoading ? Icons.hourglass_top : Icons.auto_awesome),
              label: Text(_buttonLabel),
            ),
            const SizedBox(height: 24),
            Expanded(child: Center(child: _result())),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import 'ai_service.dart';

enum AiStatus { empty, loading, success, error }

class AiPage extends StatefulWidget {
  const AiPage({super.key, required this.service});

  final AiService service;

  @override
  State<AiPage> createState() => _AiPageState();
}

class _AiPageState extends State<AiPage> {
  final _prompt = TextEditingController(
    text: 'In two sentences, what should a hotel guest do in Kuching?',
  );
  AiStatus _status = AiStatus.empty;
  String _answer = '';
  String _error = '';

  @override
  void dispose() {
    _prompt.dispose();
    super.dispose();
  }

  Future<void> _ask() async {
    final question = _prompt.text.trim();
    if (question.isEmpty) return;
    setState(() => _status = AiStatus.loading);
    try {
      final a = await widget.service.ask(question);
      if (!mounted) return;
      setState(() {
        _answer = a;
        _status = AiStatus.success;
      });
    } on AiException catch (e) {
      _fail(e.message);
    } catch (_) {
      _fail('Something went wrong.');
    }
  }

  void _fail(String message) {
    if (!mounted) return;
    setState(() {
      _error = message;
      _status = AiStatus.error;
    });
  }

  Widget _body() => switch (_status) {
    AiStatus.empty => const Text('Ask a question to begin.'),
    AiStatus.loading => const Center(child: CircularProgressIndicator()),
    AiStatus.success => Text(_answer),
    AiStatus.error => Text(
      _error,
      style: TextStyle(color: Theme.of(context).colorScheme.error),
    ),
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ask the Concierge')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _prompt,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Your question'),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: _status == AiStatus.loading ? null : _ask,
              child: const Text('Ask'),
            ),
            const SizedBox(height: 16),
            Expanded(child: SingleChildScrollView(child: _body())),
          ],
        ),
      ),
    );
  }
}

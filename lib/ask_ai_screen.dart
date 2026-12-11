// lib/ask_ai_screen.dart
// אתגר – מסך Ask AI: שדה טקסט, כפתור שליחה, תשובה

import 'package:material_ui/material_ui.dart'; // ✔ אותו import כמו בשאר קבצי ה-UI
import 'ai_service.dart';

class AskAiScreen extends StatefulWidget {
  const AskAiScreen({super.key});

  @override
  State<AskAiScreen> createState() => _AskAiScreenState();
}

class _AskAiScreenState extends State<AskAiScreen> {
  final _ai = AiService();
  final _controller = TextEditingController();
  Future<String>? _futureAnswer; // ✔ null = עוד לא שאלו כלום

  @override
  void dispose() {
    _controller.dispose(); // ✔ משחררים את ה-controller
    super.dispose();
  }

  void _send() {
    final prompt = _controller.text.trim();
    if (prompt.isEmpty) return; // ✔ לא שולחים שאלה ריקה
    setState(() {
      _futureAnswer = _ai.ask(prompt); // ✔ ה-Future נוצר בלחיצה, לא בתוך build
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ask AI'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _controller,
              decoration: const InputDecoration(
                labelText: 'Your question',
                border: OutlineInputBorder(),
              ),
              minLines: 1,
              maxLines: 4,
              onSubmitted: (_) => _send(), // ✔ Enter שולח
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: _send,
              icon: const Icon(Icons.send),
              label: const Text('Ask'),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: _futureAnswer == null
                  ? const Center(child: Text('Type a question and press Ask'))
                  : FutureBuilder<String>(
                      future: _futureAnswer,
                      builder: (context, snapshot) {
                        // ✔ אותם 3 מצבים כמו במסך הפוסטים
                        if (snapshot.connectionState == ConnectionState.waiting) {
                          return const Center(child: CircularProgressIndicator());
                        }
                        if (snapshot.hasError) {
                          return SingleChildScrollView(
                            child: Text(
                              '${snapshot.error}',
                              style: const TextStyle(color: Colors.red),
                            ),
                          );
                        }
                        return SingleChildScrollView(
                          child: SelectableText(snapshot.data ?? ''), // ✔ אפשר להעתיק את התשובה
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

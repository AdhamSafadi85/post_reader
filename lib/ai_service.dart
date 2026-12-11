// lib/ai_service.dart
// אתגר – שליחת שאלה למודל AI (Gemini של Google) וקבלת תשובה

import 'dart:convert';
import 'package:http/http.dart' as http;

// ✔ המפתח מגיע בזמן ריצה: flutter run --dart-define=AI_API_KEY=...
// ✔ הוא לא כתוב בקוד ולא נכנס ל-Git
const _apiKey = String.fromEnvironment('AI_API_KEY');

class AiService {
  // ✔ רשימת מודלים לגיבוי – אם אחד עמוס (503) עוברים לבא בתור
  static const _models = [
    'gemini-flash-latest',
    'gemini-flash-lite-latest',
    'gemini-2.5-flash',
  ];
  static const _baseUrl = 'https://generativelanguage.googleapis.com/v1beta/models';

  Future<String> ask(String prompt) async {
    // ✔ אם שכחו את --dart-define – הודעה ברורה במקום שגיאת 400/403
    if (_apiKey.isEmpty) {
      throw Exception(
        'Missing API key. Run with --dart-define=AI_API_KEY=your_key_here',
      );
    }

    // ✔ מנסים כל מודל בתורו; עוצרים בהצלחה הראשונה
    for (final model in _models) {
      final response = await _send(model, prompt);

      // ✔ 503 = עומס, 429 = מכסה – מחכים רגע ומנסים את המודל הבא
      if (response.statusCode == 503 || response.statusCode == 429) {
        await Future.delayed(const Duration(seconds: 1));
        continue;
      }
      return _parse(response);
    }

    // ✔ כל המודלים עמוסים – הודעה ידידותית במקום JSON גולמי
    throw Exception('Gemini is busy right now. Please try again in a minute.');
  }

  // ✔ שליחת הבקשה למודל מסוים
  Future<http.Response> _send(String model, String prompt) {
    return http
        .post(
          Uri.parse('$_baseUrl/$model:generateContent'),
          headers: {
            'Content-Type': 'application/json',
            'x-goog-api-key': _apiKey, // ✔ המפתח ב-header (לא ב-URL, כדי שלא יופיע בלוגים)
          },
          body: jsonEncode({
            'contents': [
              {
                'parts': [
                  {'text': prompt}, // ✔ השאלה של המשתמש
                ],
              },
            ],
          }),
        )
        .timeout(const Duration(seconds: 30)); // ✔ AI איטי יותר מ-JSONPlaceholder
  }

  // ✔ קריאת התשובה מתוך ה-JSON
  String _parse(http.Response response) {
    if (response.statusCode != 200) {
      throw Exception('AI request failed (${response.statusCode}): ${response.body}');
    }

    // ✔ utf8.decode על ה-bytes – כדי שעברית תוצג נכון
    final data = jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;

    // ✔ התשובה נמצאת ב-candidates[0].content.parts[].text
    final candidates = data['candidates'] as List<dynamic>?;
    if (candidates == null || candidates.isEmpty) {
      throw Exception('No answer returned');
    }
    final parts = candidates[0]['content']['parts'] as List<dynamic>;
    return parts.map((part) => part['text'] as String? ?? '').join('\n');
  }
}

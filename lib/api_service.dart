// lib/api_service.dart
// כל קוד הרשת של האפליקציה נמצא כאן

import 'dart:convert';                          // ✔ בשביל jsonDecode / jsonEncode
import 'package:http/http.dart' as http;        // ✔ חבילת http שהוספנו
import 'post.dart';

class ApiService {
  static const _baseUrl = 'https://jsonplaceholder.typicode.com';

  // ✔ מחזיר Future – הרשימה תגיע "מאוחר יותר" מהרשת
  Future<List<Post>> fetchPosts() async {
    final uri = Uri.parse('$_baseUrl/posts');

    // ✔ await מחכה לתשובה בלי להקפיא את ה-UI
    final response = await http
        .get(uri)
        .timeout(const Duration(seconds: 10));  // ✔ לא מחכים לנצח אם אין רשת

    // ✔ שגיאת שרת (404, 500) הופכת ל-Exception שה-UI יציג
    if (response.statusCode != 200) {
      throw Exception('Failed to load posts (${response.statusCode})');
    }

    // ✔ טקסט JSON -> List של Maps
    final List<dynamic> data = jsonDecode(response.body);

    // ✔ כל Map -> אובייקט Post
    return data
        .map((item) => Post.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  // ✔ חלק 5 – שליחת פוסט חדש לשרת עם POST
  Future<Post> createPost(Post post) async {
    final uri = Uri.parse('$_baseUrl/posts');

    final response = await http
        .post(
          uri,
          headers: {'Content-Type': 'application/json; charset=UTF-8'}, // ✔ אומרים לשרת שה-body הוא JSON
          body: jsonEncode(post.toJson()),                               // ✔ Post -> Map -> טקסט JSON
        )
        .timeout(const Duration(seconds: 10));                           // ✔ אותו timeout כמו ב-GET

    // ✔ יצירה מוצלחת מחזירה 201 Created (לא 200)
    if (response.statusCode != 201) {
      throw Exception('Failed to create post (${response.statusCode})');
    }

    // ✔ השרת מחזיר את הפוסט עם id חדש (ב-JSONPlaceholder תמיד 101)
    return Post.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
  }
}
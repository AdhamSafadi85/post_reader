// lib/post.dart
// מודל שממיר JSON לאובייקט Dart עם טיפוסים

class Post {
  final int userId;
  final int? id;          // ✔ nullable – לפוסט חדש עדיין אין id (השרת נותן אותו)
  final String title;
  final String body;

  const Post({
    required this.userId,
    this.id,
    required this.title,
    required this.body,
  });

  // ✔ JSON map -> Post (כשמקבלים נתונים מהשרת)
  factory Post.fromJson(Map<String, dynamic> json) {
    return Post(
      userId: json['userId'] as int,   // ✔ המפתחות חייבים להיות זהים ל-JSON (כולל אותיות גדולות/קטנות)
      id: json['id'] as int?,
      title: json['title'] as String,
      body: json['body'] as String,
    );
  }

  // ✔ Post -> JSON map (כששולחים נתונים לשרת ב-POST)
  Map<String, dynamic> toJson() => {
        'userId': userId,
        'title': title,
        'body': body,
      };
}
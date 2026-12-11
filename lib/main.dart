// lib/main.dart
// מסך רשימת הפוסטים – FutureBuilder עם 3 מצבים + pull-to-refresh + POST

import 'package:material_ui/material_ui.dart'; // ✔ ה-import של גרסת Flutter החדשה (במקום flutter/material.dart)
import 'api_service.dart';                       // ✔ קוד הרשת
import 'post.dart';                              // ✔ המודל
import 'ask_ai_screen.dart';                     // ✔ אתגר – מסך Ask AI

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Post Reader',                              // ✔ שם האפליקציה
      debugShowCheckedModeBanner: false,                 // ✔ בלי סרט DEBUG בצילומי המסך
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
      ),
      home: const PostListScreen(),                      // ✔ המסך הראשי שלנו במקום מסך המונה
    );
  }
}

// ✔ StatefulWidget – כי צריך לשמור את ה-Future בין בנייה לבנייה
class PostListScreen extends StatefulWidget {
  const PostListScreen({super.key});

  @override
  State<PostListScreen> createState() => _PostListScreenState();
}

class _PostListScreenState extends State<PostListScreen> {
  final _api = ApiService();
  late Future<List<Post>> _futurePosts; // ✔ ה-Future נשמר כשדה

  @override
  void initState() {
    super.initState();
    _futurePosts = _api.fetchPosts(); // ✔ נוצר פעם אחת ב-initState, לא בתוך build
  }

  // ✔ טעינה מחדש – משמש גם את כפתור Retry וגם את ה-RefreshIndicator
  Future<void> _reload() async {
    final future = _api.fetchPosts();
    setState(() {
      _futurePosts = future;          // ✔ Future חדש -> FutureBuilder בונה מחדש
    });
    try {
      await future;                   // ✔ ה-RefreshIndicator מסתובב עד שהטעינה מסתיימת
    } catch (_) {
      // ✔ השגיאה כבר מוצגת ע"י FutureBuilder – לא צריך לזרוק אותה שוב
    }
  }

  // ✔ חלק 5 – שליחת POST והצגת SnackBar
  Future<void> _createPost() async {
    final messenger = ScaffoldMessenger.of(context); // ✔ לוקחים לפני ה-await (context בטוח)
    try {
      final created = await _api.createPost(
        const Post(userId: 1, title: 'Hello from Flutter', body: 'My first POST'),
      );
      messenger.showSnackBar(
        SnackBar(content: Text('Created post #${created.id}')), // ✔ "Created post #101"
      );
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text('Error: $e')),                   // ✔ גם כשל מוצג למשתמש
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Posts'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          // ✔ אתגר – כפתור שפותח את מסך Ask AI
          IconButton(
            icon: const Icon(Icons.auto_awesome),
            tooltip: 'Ask AI',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const AskAiScreen()),
            ),
          ),
        ],
      ),
      body: FutureBuilder<List<Post>>(
        future: _futurePosts, // ✔ משתמשים ב-Future השמור – build לא יוצר בקשה חדשה
        builder: (context, snapshot) {
          // ✔ מצב 1: טעינה – ספינר רק כשאין עדיין נתונים
          // ✔ ב-pull-to-refresh הרשימה הישנה נשארת והחץ של RefreshIndicator מסתובב
          if (snapshot.connectionState == ConnectionState.waiting && !snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          // ✔ מצב 2: שגיאה – טקסט + כפתור Retry
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline, size: 48, color: Colors.red),
                    const SizedBox(height: 12),
                    Text(
                      'Something went wrong:\n${snapshot.error}',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: _reload,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }

          // ✔ מצב 3: נתונים
          final posts = snapshot.data ?? [];
          return RefreshIndicator(
            onRefresh: _reload, // ✔ pull-to-refresh
            child: ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(), // ✔ מאפשר משיכה גם כשהרשימה קצרה
              itemCount: posts.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final post = posts[index];
                return ListTile(
                  leading: CircleAvatar(child: Text('${post.id}')), // ✔ מספר הפוסט
                  title: Text(
                    post.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,                 // ✔ כותרת מקוצרת
                  ),
                  subtitle: Text(
                    post.body,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,                 // ✔ גוף מקוצר
                  ),
                );
              },
            ),
          );
        },
      ),
      // ✔ חלק 5 – כפתור צף ששולח POST
      floatingActionButton: FloatingActionButton(
        onPressed: _createPost,
        tooltip: 'Create post',
        child: const Icon(Icons.add),
      ),
    );
  }
}

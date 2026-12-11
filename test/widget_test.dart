// test/widget_test.dart
// ✔ הבדיקה המקורית בדקה את מסך המונה שהוסר – הוחלפה בבדיקה של המסך החדש

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:post_reader/main.dart';

void main() {
  testWidgets('PostListScreen shows a loading spinner first', (tester) async {
    await tester.pumpWidget(const MyApp());

    // ✔ לפני שהרשת עונה – רואים ספינר וכותרת
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Posts'), findsOneWidget);
  });
}

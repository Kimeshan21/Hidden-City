import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hidden_city/screens/my_posts_screen.dart';

void main() {
  testWidgets('Posts without edit metadata render with editing disabled', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: MyPostsScreen(
          loadPosts: () async => [
            {'id': 'old-post', 'title': 'Old park', 'status': 'approved'},
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Old park'), findsOneWidget);
    expect(
      tester.widget<TextButton>(find.byType(TextButton)).onPressed,
      isNull,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Three used edits disable editing and show zero left', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: MyPostsScreen(
          loadPosts: () async => [
            {
              'id': 'post',
              'title': 'Park',
              'status': 'pending',
              'edit_count': 3,
            },
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('pending · 0 edits left'), findsOneWidget);
    expect(
      tester.widget<TextButton>(find.byType(TextButton)).onPressed,
      isNull,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('A stalled load times out and allows retry', (tester) async {
    var attempts = 0;
    final stalled = Completer<List<Map<String, dynamic>>>();
    await tester.pumpWidget(
      MaterialApp(
        home: MyPostsScreen(
          loadPosts: () {
            attempts++;
            return attempts == 1 ? stalled.future : Future.value([]);
          },
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 16));
    await tester.pump();
    expect(find.text('Retry'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('You have not posted any places yet.'), findsOneWidget);
    expect(attempts, 2);
    expect(tester.takeException(), isNull);
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hidden_city/models/discovery.dart';
import 'package:hidden_city/widgets/discovery_card.dart';
import 'package:latlong2/latlong.dart';

void main() {
  testWidgets(
    'Opening a review shows its complete scrollable text and returns to the list',
    (tester) async {
      final review = List.filled(100, 'A lovely place to visit.').join(' ');
      final discovery = Discovery(
        id: 'review-1',
        title: 'Hidden garden',
        description: review,
        categoryName: 'Parks & Nature',
        location: const LatLng(-29.85, 31.02),
        locationName: 'Durban',
        address: null,
        lastConfirmedAt: DateTime(2026, 11, 13),
        createdAt: DateTime(2026, 11, 13),
        authorName: null,
        authorAvatar: null,
        imagePath: null,
      );
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: DiscoveryCard(discovery: discovery),
            ),
          ),
        ),
      );
      expect(tester.widget<Text>(find.text(review)).maxLines, 3);
      await tester.tap(find.text('Hidden garden'));
      await tester.pumpAndSettle();
      expect(find.text('Full review'), findsOneWidget);
      expect(tester.widget<Text>(find.text(review)).maxLines, isNull);
      await tester.drag(
        find.byType(SingleChildScrollView).last,
        const Offset(0, -600),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(tester.widget<Text>(find.text(review)).maxLines, 3);
    },
  );
}

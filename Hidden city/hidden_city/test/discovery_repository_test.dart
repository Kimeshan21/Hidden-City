import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:hidden_city/repositories/discovery_repository.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Map<String, dynamic> post(String id, {String? imagePath}) => {
  'id': id,
  'title': 'Review $id',
  'description': 'Full review for $id',
  'latitude': -29.85,
  'longitude': 31.02,
  'last_confirmed_at': '2026-11-13T10:00:00Z',
  'created_at': '2026-11-13T10:00:00Z',
  if (imagePath != null) 'image_path': imagePath,
};

void main() {
  test(
    'Loads uploaded photos by post ID when the view omits image_path',
    () async {
      final client = SupabaseClient(
        'https://example.supabase.co',
        'test-key',
        httpClient: MockClient((request) async {
          if (request.url.path.endsWith('/approved_discoveries')) {
            return http.Response(
              jsonEncode([post('a'), post('b'), post('c')]),
              200,
              request: request,
              headers: {'content-type': 'application/json'},
            );
          }
          expect(request.url.path, endsWith('/post_images'));
          expect(request.url.queryParameters['post_id'], 'in.("a","b","c")');
          expect(
            request.url.queryParameters['order'],
            'display_order.asc.nullslast,created_at.asc.nullslast',
          );
          return http.Response(
            jsonEncode([
              {'post_id': 'b', 'storage_path': 'user/b.jpg'},
              {'post_id': 'a', 'storage_path': 'user/a.jpg'},
              {'post_id': 'a', 'storage_path': 'user/a-second.jpg'},
            ]),
            200,
            request: request,
            headers: {'content-type': 'application/json'},
          );
        }),
      );
      addTearDown(client.dispose);
      final results = await DiscoveryRepository(client: client)
          .fetchApprovedDiscoveries();
      expect(results.map((post) => post.imagePath), [
        'user/a.jpg',
        'user/b.jpg',
        null,
      ]);
      expect(results.first.description, 'Full review for a');
    },
  );

  test(
    'Keeps photos supplied by the updated view without another query',
    () async {
      var requests = 0;
      final client = SupabaseClient(
        'https://example.supabase.co',
        'test-key',
        httpClient: MockClient((request) async {
          requests++;
          expect(request.url.path, endsWith('/approved_discoveries'));
          return http.Response(
            jsonEncode([post('a', imagePath: 'user/a.jpg')]),
            200,
            request: request,
            headers: {'content-type': 'application/json'},
          );
        }),
      );
      addTearDown(client.dispose);
      final results = await DiscoveryRepository(client: client)
          .fetchApprovedDiscoveries();
      expect(results.single.imagePath, 'user/a.jpg');
      expect(requests, 1);
    },
  );
}

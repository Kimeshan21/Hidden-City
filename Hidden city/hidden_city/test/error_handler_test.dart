import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hidden_city/errors/error_handler.dart';

void main() {
  test('initialization preserves previous handlers and registers only once', () {
    final originalFlutter = FlutterError.onError;
    final originalPlatform = PlatformDispatcher.instance.onError;
    var flutterCalls = 0;
    var platformCalls = 0;
    FlutterError.onError = (_) => flutterCalls++;
    PlatformDispatcher.instance.onError = (_, _) {
      platformCalls++;
      return true;
    };

    try {
      ErrorHandler.initialize();
      final registered = FlutterError.onError;
      ErrorHandler.initialize();
      expect(FlutterError.onError, same(registered));
      FlutterError.onError!(FlutterErrorDetails(exception: StateError('test')));
      expect(flutterCalls, 1);
      expect(
        PlatformDispatcher.instance.onError!(StateError('test'), StackTrace.current),
        isTrue,
      );
      expect(platformCalls, 1);
    } finally {
      FlutterError.onError = originalFlutter;
      PlatformDispatcher.instance.onError = originalPlatform;
    }
  });

  testWidgets('blank errors show fallback and unmounted contexts are ignored',
      (tester) async {
    late BuildContext context;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(body: Builder(builder: (value) {
        context = value;
        return const SizedBox();
      })),
    ));
    ErrorHandler.showErrorSnackBar(context, '   ');
    await tester.pumpAndSettle();
    expect(find.text('Something went wrong. Please try again.'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    ErrorHandler.showErrorSnackBar(context, 'Ignored');
    expect(tester.takeException(), isNull);
  });

  testWidgets('recoverable errors hide the raw exception from users',
      (tester) async {
    late BuildContext context;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(body: Builder(builder: (value) {
        context = value;
        return const SizedBox();
      })),
    ));
    ErrorHandler.handleRecoverableError(
        context, 'sign in', StateError('password=private'));
    await tester.pumpAndSettle();
    expect(find.text('Something went wrong. Please try again.'), findsOneWidget);
    expect(find.textContaining('private'), findsNothing);
  });
}

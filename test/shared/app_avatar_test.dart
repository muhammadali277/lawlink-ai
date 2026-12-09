import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lawlink/shared/widgets/app_avatar.dart';

Widget _wrap(Widget child) => MaterialApp(
  home: Scaffold(body: Center(child: child)),
);

void main() {
  testWidgets('shows initials and makes no network request without a URL', (
    tester,
  ) async {
    await tester.pumpWidget(_wrap(const AppAvatar(name: 'sara khan')));
    expect(find.text('S'), findsOneWidget);
    expect(find.byType(CachedNetworkImage), findsNothing);
  });

  testWidgets('blank URLs are treated as missing', (tester) async {
    await tester.pumpWidget(
      _wrap(const AppAvatar(imageUrl: '   ', name: 'Ali')),
    );
    expect(find.text('A'), findsOneWidget);
    expect(find.byType(CachedNetworkImage), findsNothing);
  });

  testWidgets('a custom placeholder replaces the initials', (tester) async {
    await tester.pumpWidget(
      _wrap(const AppAvatar(placeholder: Icon(Icons.person))),
    );
    expect(find.byIcon(Icons.person), findsOneWidget);
  });

  test('initialsOf handles empty names', () {
    expect(AppAvatar.initialsOf(null), '?');
    expect(AppAvatar.initialsOf('  '), '?');
    expect(AppAvatar.initialsOf('zara'), 'Z');
  });
}

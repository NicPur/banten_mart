import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pasar_banten/app/views/widgets/list_state_view.dart';

void main() {
  testWidgets('loading uses a static skeleton when motion is disabled', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: Scaffold(
            body: ListStateView<int>(
              loading: true,
              items: const [],
              emptyMessage: 'Daftar kosong',
              builder: (_, _) => const Text('Data tersedia'),
            ),
          ),
        ),
      ),
    );
    expect(find.byType(Animate), findsNothing);
    expect(find.bySemanticsLabel('Memuat daftar'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

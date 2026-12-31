import 'package:flutter_test/flutter_test.dart';

import 'package:docura/app.dart';

void main() {
  testWidgets('Docura app shell renders navigation', (tester) async {
    await tester.pumpWidget(const DocuraApp());
    await tester.pumpAndSettle();
    expect(find.text('Docura'), findsWidgets);
    expect(find.text('Services'), findsWidgets);
    expect(find.text('Checklists'), findsOneWidget);
    expect(find.text('Guide'), findsOneWidget);
  });
}

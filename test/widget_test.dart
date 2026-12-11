import 'package:flutter_test/flutter_test.dart';

import 'package:cerradovivo/app.dart';

void main() {
  testWidgets('App abre sem erros', (WidgetTester tester) async {
    await tester.pumpWidget(const CerradoVivoApp());
    expect(find.byType(CerradoVivoApp), findsOneWidget);
  });
}

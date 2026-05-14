import 'package:flutter_test/flutter_test.dart';

import 'package:taskshare_app/main.dart';

void main() {
  testWidgets('TaskShare smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('TaskShare'), findsOneWidget);
    expect(find.text('Tarefas'), findsOneWidget);
    expect(find.text('Usuarios'), findsOneWidget);
  });
}

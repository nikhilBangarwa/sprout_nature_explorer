import 'package:flutter_test/flutter_test.dart';

import 'package:sprout_nature_explorer/app/nature_explorer_app.dart';

void main() {
  testWidgets('renders Nature Explorer home screen', (WidgetTester tester) async {
    await tester.pumpWidget(const NatureExplorerApp());

    expect(find.textContaining('Nature Explorer'), findsOneWidget);
    expect(find.textContaining('Balloon Pop'), findsOneWidget);
    expect(find.textContaining('Nature Hunt'), findsOneWidget);
  });
}

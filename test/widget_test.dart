import 'package:flutter_test/flutter_test.dart';

import 'package:sprout_nature_explorer/app/nature_explorer_app.dart';

void main() {
  testWidgets('renders Nature Explorer home screen', (WidgetTester tester) async {
    await tester.pumpWidget(const NatureExplorerApp());

    expect(find.text('Nature Explorer'), findsOneWidget);
    expect(find.text('Balloon Pop Adventure'), findsOneWidget);
    expect(find.text('Nature Hunt Adventure'), findsOneWidget);
  });
}

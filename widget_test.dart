import 'package:flutter_test/flutter_test.dart';
import 'package:qenaride/main.dart';

void main() {
  testWidgets('QenaRide entry screen renders properly', (WidgetTester tester) async {
    await tester.pumpWidget(const QenaRideApp());
    expect(find.textContaining('QenaRide'), findsWidgets);
  });
}

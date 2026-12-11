import 'package:flutter_test/flutter_test.dart';
import 'package:tennis_duel/main.dart';

void main() {
  testWidgets('Tennis Duel shows 2 player game',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    expect(find.text('START / RESTART'), findsOneWidget);
    expect(find.text('PLAYER 1'), findsOneWidget);
    expect(find.text('PLAYER 2'), findsOneWidget);
    expect(find.text('TAP START TO PLAY'), findsOneWidget);
  });
}
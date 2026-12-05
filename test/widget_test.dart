import 'package:flutter_test/flutter_test.dart';
import 'package:peerprep_app/main.dart';

void main() {
  testWidgets('boots to onboarding and can walk to role selection',
      (tester) async {
    await tester.pumpWidget(const PeerPrepApp());
    await tester.pumpAndSettle(); // flush entrance timers + animations

    expect(find.text('PEERPREP'), findsOneWidget);
    expect(find.text('GET STARTED'), findsOneWidget);

    await tester.tap(find.text('GET STARTED'));
    await tester.pumpAndSettle();

    expect(find.text('Student'), findsOneWidget);
    expect(find.text('Tutor'), findsOneWidget);
  });
}

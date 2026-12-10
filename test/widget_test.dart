import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_simulator/main.dart';

void main() {
  testWidgets('wallet home renders', (tester) async {
    await tester.pumpWidget(const WalletApp());
    expect(find.text('Your Wallet'), findsOneWidget);
    expect(find.text('Quick actions'), findsOneWidget);
  });
}

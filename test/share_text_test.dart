import 'package:flutter_test/flutter_test.dart';
import 'package:wallet/hive_adapters/WalletAdapter.dart';
import 'package:wallet/ui/screens/wallet_screen.dart';

void main() {
  final card = WalletAdapter('ICICI', 1232332123123122, 'Ayaan', '04/30', '234');

  test('share text includes every card field', () {
    expect(
      WalletScreen.shareText(card, includeCvv: true),
      'ICICI\n'
      'Card number: 1232 3321 2312 3122\n'
      'Card holder: AYAAN\n'
      'Expiry: 04/30\n'
      'CVV: 234',
    );
  });

  test('CVV can be left out', () {
    final text = WalletScreen.shareText(card, includeCvv: false);
    expect(text, isNot(contains('CVV')));
    expect(text, isNot(contains('234\n')));
    expect(text.endsWith('Expiry: 04/30'), isTrue);
  });
}

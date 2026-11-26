import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:wallet/hive_adapters/WalletAdapter.dart';

void main() {
  late Directory dir;

  setUpAll(() {
    Hive.registerAdapter(WalletAdapterAdapter());
  });

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('cardfold_test');
    Hive.init(dir.path);
  });

  tearDown(() async {
    await Hive.close();
    await dir.delete(recursive: true);
  });

  test('cards round-trip through an encrypted box and are not stored in plaintext', () async {
    final cipher = HiveAesCipher(Hive.generateSecureKey());
    final box = await Hive.openBox<WalletAdapter>('walletCards', encryptionCipher: cipher);
    await box.put('key_Visa', WalletAdapter('Visa', 4111111111111111, 'JANE DOE', '12/29', '123'));
    await box.close();

    final reopened = await Hive.openBox<WalletAdapter>('walletCards', encryptionCipher: cipher);
    final card = reopened.get('key_Visa')!;
    expect(card.cardNumber, 4111111111111111);
    expect(card.holderName, 'JANE DOE');
    expect(card.cvv, '123');
    await reopened.close();

    final raw = await File('${dir.path}/walletcards.hive').readAsString(encoding: const Latin1Codec());
    expect(raw.contains('JANE DOE'), isFalse);
  });
}

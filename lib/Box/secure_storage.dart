import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hive/hive.dart';
import 'package:wallet/hive_adapters/WalletAdapter.dart';

const _keyName = 'hive_wallet_key';
const _secureBoxName = 'walletCards';
const _legacyPlaintextBoxName = 'walletBox';

/// Opens the AES-256 encrypted card box. The encryption key is generated once
/// and kept in Android Keystore-backed secure storage.
///
/// Cards saved by earlier builds (unencrypted `walletBox`) are moved into the
/// encrypted box, and the plaintext file is then deleted.
Future<Box<WalletAdapter>> openSecureWalletBox() async {
  const storage = FlutterSecureStorage();

  var encodedKey = await storage.read(key: _keyName);
  if (encodedKey == null) {
    encodedKey = base64UrlEncode(Hive.generateSecureKey());
    await storage.write(key: _keyName, value: encodedKey);
  }
  final cipher = HiveAesCipher(base64Url.decode(encodedKey));

  final box = await Hive.openBox<WalletAdapter>(_secureBoxName, encryptionCipher: cipher);

  if (await Hive.boxExists(_legacyPlaintextBoxName)) {
    final legacy = await Hive.openBox<WalletAdapter>(_legacyPlaintextBoxName);
    if (legacy.isNotEmpty) {
      await box.putAll(Map<dynamic, WalletAdapter>.from(legacy.toMap()));
      await box.flush();
    }
    await legacy.deleteFromDisk();
  }

  return box;
}

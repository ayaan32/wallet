import 'package:flutter/material.dart';
import 'package:wallet/Box/boxWallet.dart';
import 'package:wallet/ui/widgets/card_form.dart';

class AddWallet extends StatelessWidget {
  const AddWallet({super.key});

  @override
  Widget build(BuildContext context) {
    return CardForm(
      title: 'Add card',
      submitLabel: 'Save card',
      onSubmit: (wallet) {
        boxWallets.put('key_${wallet.cardNickname}', wallet);
        Navigator.pop(context);
      },
    );
  }
}

import 'package:flutter/material.dart';
import 'package:wallet/Box/boxWallet.dart';
import 'package:wallet/ui/widgets/card_form.dart';

class ModifyWalletScreen extends StatelessWidget {
  const ModifyWalletScreen({super.key, required this.index});
  final int index;

  @override
  Widget build(BuildContext context) {
    return CardForm(
      title: 'Edit card',
      submitLabel: 'Save changes',
      initial: boxWallets.getAt(index),
      onSubmit: (wallet) {
        boxWallets.putAt(index, wallet);
        // Back to the detail page, which rebuilds from the box.
        Navigator.pop(context);
      },
    );
  }
}

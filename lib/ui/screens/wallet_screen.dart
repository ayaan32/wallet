import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:share_plus/share_plus.dart';
import 'package:wallet/Box/boxWallet.dart';
import 'package:wallet/ui/screens/modify_wallet_screen.dart';
import 'package:wallet/ui/theme.dart';
import 'package:wallet/ui/widgets/wallet_card_view.dart';

class WalletScreen extends StatelessWidget {
  const WalletScreen({super.key, required this.index});
  final int index;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: boxWallets.listenable(),
      builder: (context, Box<dynamic> box, _) {
        // The card may have just been deleted while this page is popping.
        if (index >= box.length) return const Scaffold();
        final wallet = box.getAt(index);
        final number = wallet.cardNumber.toString();

        return Scaffold(
          appBar: AppBar(
            title: Text(wallet.cardNickname),
            actions: [
              IconButton(
                tooltip: 'Share card details',
                icon: const Icon(Icons.share_outlined),
                onPressed: () => _confirmShare(context, wallet),
              ),
              const SizedBox(width: 4),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            children: [
              Hero(
                tag: 'card-$index',
                child: WalletCardView(
                  nickname: wallet.cardNickname,
                  cardNumber: number,
                  holderName: wallet.holderName,
                  expiry: wallet.expiry,
                ),
              ),
              const SizedBox(height: 28),
              Container(
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  children: [
                    _fieldWidget(context, 'Card number',
                        number.replaceAllMapped(RegExp(r'.{4}'), (m) => '${m.group(0)} ').trim(), number),
                    const Divider(indent: 18, endIndent: 18),
                    _fieldWidget(context, 'Card holder', wallet.holderName.toUpperCase(), wallet.holderName),
                    const Divider(indent: 18, endIndent: 18),
                    Row(
                      children: [
                        Expanded(child: _fieldWidget(context, 'Expiry', wallet.expiry, wallet.expiry)),
                        Container(width: 1, height: 44, color: AppColors.border),
                        Expanded(child: _fieldWidget(context, 'CVV', wallet.cvv, wallet.cvv)),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      icon: const Icon(Icons.edit_outlined, size: 20),
                      label: const Text('Edit'),
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => ModifyWalletScreen(index: index)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.delete_outline, size: 20),
                      label: const Text('Delete'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.danger,
                        side: BorderSide(color: AppColors.danger.withValues(alpha: 0.4)),
                      ),
                      onPressed: () => _confirmDelete(context),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  /// Builds the plain-text message that is handed to the Android share sheet.
  static String shareText(dynamic wallet, {required bool includeCvv}) {
    final number = wallet.cardNumber.toString().replaceAllMapped(RegExp(r'.{4}'), (m) => '${m.group(0)} ').trim();
    String line(String label, String value) => '$label: ${value.isNotEmpty ? value : 'Not provided'}';
    return [
      wallet.cardNickname,
      line('Card number', number),
      line('Card holder', wallet.holderName.toUpperCase()),
      line('Expiry', wallet.expiry),
      if (includeCvv) line('CVV', wallet.cvv),
    ].join('\n');
  }

  void _confirmShare(BuildContext context, dynamic wallet) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      showDragHandle: true,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (sheetContext) => _ShareSheet(
        buildText: (includeCvv) => shareText(wallet, includeCvv: includeCvv),
        subject: '${wallet.cardNickname} card details',
      ),
    );
  }

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.surface,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('Delete card?'),
          content: const Text('This card will be removed from this device. This can\'t be undone.'),
          actions: [
            TextButton(
              child: const Text('Cancel', style: TextStyle(color: AppColors.muted)),
              onPressed: () => Navigator.of(dialogContext).pop(),
            ),
            TextButton(
              child: const Text('Delete', style: TextStyle(color: AppColors.danger, fontWeight: FontWeight.w600)),
              onPressed: () {
                Navigator.of(dialogContext).pop(); // Close dialog
                Navigator.of(context).pop(); // Return to home page
                boxWallets.deleteAt(index);
              },
            ),
          ],
        );
      },
    );
  }

  Widget _fieldWidget(BuildContext context, String header, String data, String copyData) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 14, 8, 14),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  header.toUpperCase(),
                  style: const TextStyle(
                    color: AppColors.muted,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.1,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  data.isNotEmpty ? data : 'Not provided',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: data.isNotEmpty ? AppColors.ink : AppColors.muted,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Copy $header',
            icon: const Icon(Icons.copy_rounded, size: 19, color: AppColors.muted),
            onPressed: () {
              Clipboard.setData(ClipboardData(text: copyData));
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(SnackBar(
                  content: Text('$header copied'),
                  duration: const Duration(seconds: 1),
                ));
            },
          ),
        ],
      ),
    );
  }
}

class _ShareSheet extends StatefulWidget {
  const _ShareSheet({required this.buildText, required this.subject});

  final String Function(bool includeCvv) buildText;
  final String subject;

  @override
  State<_ShareSheet> createState() => _ShareSheetState();
}

class _ShareSheetState extends State<_ShareSheet> {
  bool _includeCvv = true;

  Future<void> _share() async {
    final text = widget.buildText(_includeCvv);
    Navigator.of(context).pop();
    await SharePlus.instance.share(ShareParams(text: text, subject: widget.subject));
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Share card details',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.ink),
            ),
            const SizedBox(height: 6),
            const Text(
              'Anyone who receives this can use your card. Only share it with people and apps you trust.',
              style: TextStyle(fontSize: 14, color: AppColors.muted),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(AppTheme.radius),
                border: Border.all(color: AppColors.border),
              ),
              child: Text(
                widget.buildText(_includeCvv),
                style: const TextStyle(
                  fontSize: 14,
                  height: 1.5,
                  color: AppColors.ink,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
            ),
            const SizedBox(height: 4),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Include CVV', style: TextStyle(fontWeight: FontWeight.w600)),
              value: _includeCvv,
              onChanged: (v) => setState(() => _includeCvv = v),
            ),
            const SizedBox(height: 8),
            FilledButton.icon(
              icon: const Icon(Icons.share_outlined, size: 20),
              label: const Text('Share'),
              onPressed: _share,
            ),
          ],
        ),
      ),
    );
  }
}

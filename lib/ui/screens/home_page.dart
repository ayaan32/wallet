import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:wallet/Box/boxWallet.dart';
import 'package:wallet/ui/screens/wallet_screen.dart';
import 'package:wallet/ui/theme.dart';
import 'package:wallet/ui/widgets/wallet_card_view.dart';

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});
  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  void _navigateToAddwalletScreen() {
    Navigator.pushNamed(context, '/add_wallet_screen');
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: boxWallets.listenable(),
      builder: (context, Box<dynamic> box, _) {
        final count = box.length;

        return Scaffold(
          appBar: AppBar(
            toolbarHeight: 72,
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.title,
                  style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800, letterSpacing: -0.5),
                ),
                if (count > 0)
                  Text(
                    '$count ${count == 1 ? 'card' : 'cards'} stored on this device',
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.muted),
                  ),
              ],
            ),
          ),
          body: count == 0
              ? _emptyListWidget()
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 110),
                  itemCount: count,
                  separatorBuilder: (_, __) => const SizedBox(height: 18),
                  itemBuilder: (BuildContext context, int index) {
                    final wallet = box.getAt(index);
                    return GestureDetector(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => WalletScreen(index: index)),
                      ),
                      child: Hero(
                        tag: 'card-$index',
                        child: WalletCardView(
                          nickname: wallet.cardNickname,
                          cardNumber: wallet.cardNumber.toString(),
                          holderName: wallet.holderName,
                          expiry: wallet.expiry,
                        ),
                      ),
                    );
                  },
                ),
          floatingActionButton: count == 0
              ? null
              : FloatingActionButton.extended(
                  onPressed: _navigateToAddwalletScreen,
                  icon: const Icon(Icons.add),
                  label: const Text('Add card', style: TextStyle(fontWeight: FontWeight.w600)),
                ),
        );
      },
    );
  }

  Widget _emptyListWidget() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(32, 0, 32, 80),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 112,
              height: 112,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.teal.withValues(alpha: 0.08),
              ),
              child: const Icon(Icons.credit_card_rounded, size: 52, color: AppColors.teal),
            ),
            const SizedBox(height: 24),
            const Text(
              'No cards yet',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.ink),
            ),
            const SizedBox(height: 8),
            const Text(
              'Add your first card to keep its details safe and handy on this device.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 15, height: 1.4, color: AppColors.muted),
            ),
            const SizedBox(height: 28),
            FilledButton.icon(
              onPressed: _navigateToAddwalletScreen,
              icon: const Icon(Icons.add),
              label: const Text('Add a card'),
              style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 28)),
            ),
          ],
        ),
      ),
    );
  }
}

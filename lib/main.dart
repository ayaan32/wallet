import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:wallet/Box/boxWallet.dart';
import 'package:wallet/Box/secure_storage.dart';
import 'package:wallet/hive_adapters/WalletAdapter.dart';
import 'package:wallet/providers/add_wallet_provider.dart';
import 'package:wallet/ui/screens/add_wallet_screen.dart';
import 'package:wallet/ui/screens/home_page.dart';
import 'package:wallet/ui/theme.dart';
import 'package:wallet/ui/widgets/app_lock.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.dark.copyWith(
    statusBarColor: Colors.transparent, // transparent status bar
  ));

  await Hive.initFlutter();
  Hive.registerAdapter(WalletAdapterAdapter());
  boxWallets = await openSecureWalletBox();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => AddWalletProvider())
      ],
      child: MaterialApp(
        routes: {
          '/add_wallet_screen': (context) => const AddWallet(),
        },
        debugShowCheckedModeBanner: false,
        title: 'Cardfold',
        theme: AppTheme.light,
        // Wraps every route so pushed screens are covered by the lock too.
        builder: (context, child) => AppLock(child: child!),
        home: const MyHomePage(title: 'Cardfold'),
      ),
    );
  }
}

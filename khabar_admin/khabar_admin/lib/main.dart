import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import 'core/i18n.dart';
import 'core/theme.dart';
import 'data/session.dart';
import 'screens/login_screen.dart';
import 'screens/shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await session.restore();
  await lang.load(); // saved हिंदी / English choice
  runApp(const AdminApp());
}

class _Scroll extends MaterialScrollBehavior {
  @override
  Set<PointerDeviceKind> get dragDevices =>
      {PointerDeviceKind.touch, PointerDeviceKind.mouse, PointerDeviceKind.trackpad};
}

class AdminApp extends StatelessWidget {
  const AdminApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: tr('मध्य केसरी | एडमिन पैनल', 'Madhya Kesari | Admin panel'),
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      scrollBehavior: _Scroll(),
      home: ListenableBuilder(
        listenable: session,
        builder: (context, _) => session.isLoggedIn ? const AdminShell() : const LoginScreen(),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'data/store.dart';
import 'screens/home_screen.dart';
import 'screens/lock_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = await Store.load();
  runApp(MekhzanApp(store: store));
}

class MekhzanApp extends StatefulWidget {
  final Store store;
  const MekhzanApp({super.key, required this.store});

  @override
  State<MekhzanApp> createState() => _MekhzanAppState();
}

class _MekhzanAppState extends State<MekhzanApp> with WidgetsBindingObserver {
  bool _unlocked = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // إعادة القفل عند مغادرة التطبيق
    if (state == AppLifecycleState.paused && _unlocked) {
      setState(() => _unlocked = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        final locked = widget.store.hasPin && !_unlocked;
        return MaterialApp(
          title: 'مخزن',
          debugShowCheckedModeBanner: false,
          locale: const Locale('ar'),
          supportedLocales: const [Locale('ar')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          theme: ThemeData(
            useMaterial3: true,
            colorSchemeSeed: const Color(0xFF1E88E5),
          ),
          home: locked
              ? LockScreen(
                  store: widget.store,
                  onUnlock: () => setState(() => _unlocked = true),
                )
              : HomeScreen(store: widget.store),
        );
      },
    );
  }
}

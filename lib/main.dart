import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:lingua_app/firebase_options.dart';
import 'auth_gate.dart';
import 'home_screen.dart';
import 'language_screen.dart';
import 'store.dart';
import 'widgets.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  final store = await AppStore.load();
  runApp(LinguaApp(store: store));
}

class LinguaApp extends StatelessWidget {
  final AppStore store;
  const LinguaApp({super.key, required this.store});

  @override
  Widget build(BuildContext context) {
    const transitions = PageTransitionsTheme(builders: {
      TargetPlatform.android: ZoomPageTransitionsBuilder(),
      TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
      TargetPlatform.windows: ZoomPageTransitionsBuilder(),
      TargetPlatform.macOS: ZoomPageTransitionsBuilder(),
      TargetPlatform.linux: ZoomPageTransitionsBuilder(),
    });
    return AppScope(
      store: store,
      child: MaterialApp(
        title: 'Lingua',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: kPurple),
          scaffoldBackgroundColor: kBg,
          pageTransitionsTheme: transitions,
          appBarTheme: const AppBarTheme(
              backgroundColor: kBg, elevation: 0, scrolledUnderElevation: 0,
              titleTextStyle: TextStyle(color: Colors.black87, fontSize: 20, fontWeight: FontWeight.bold)),
        ),
        // First launch shows language selection, then switches to Home.
        home: AuthGate(
          child: ListenableBuilder(
            listenable: store,
            builder: (_, __) =>
                store.onboarded ? const HomeScreen() : const LanguageScreen(firstRun: true),
          ),
        ),
      ),
    );
  }
}

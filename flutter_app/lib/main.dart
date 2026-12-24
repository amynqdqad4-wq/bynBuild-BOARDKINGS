import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'models/player_profile.dart';
import 'screens/auth_screen.dart';
import 'screens/home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  final prefs = await SharedPreferences.getInstance();
  runApp(BoardKingsApp(prefs: prefs));
}

class BoardKingsApp extends StatefulWidget {
  const BoardKingsApp({super.key, required this.prefs});
  final SharedPreferences prefs;

  @override
  State<BoardKingsApp> createState() => _BoardKingsAppState();
}

class _BoardKingsAppState extends State<BoardKingsApp> {
  bool _arabic = true;

  @override
  void initState() {
    super.initState();
    _arabic = widget.prefs.getBool('arabic') ?? true;
  }

  void setLanguage(bool arabic) {
    setState(() => _arabic = arabic);
    widget.prefs.setBool('arabic', arabic);
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: _arabic ? TextDirection.rtl : TextDirection.ltr,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'BOARD KINGS',
        theme: ThemeData(
          useMaterial3: true,
          brightness: Brightness.dark,
          scaffoldBackgroundColor: const Color(0xFF0B0C0F),
          colorScheme: const ColorScheme.dark(
            primary: Color(0xFFD4AF37),
            secondary: Color(0xFFE7C76A),
            surface: Color(0xFF17191E),
          ),
          fontFamily: null,
          cardTheme: CardTheme(
            color: const Color(0xFF17191E),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
          ),
        ),
        home: AuthGate(prefs: widget.prefs, arabic: _arabic, setLanguage: setLanguage),
      ),
    );
  }
}

class AuthGate extends StatefulWidget {
  const AuthGate({
    super.key,
    required this.prefs,
    required this.arabic,
    required this.setLanguage,
  });
  final SharedPreferences prefs;
  final bool arabic;
  final ValueChanged<bool> setLanguage;

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  late PlayerProfile profile;

  @override
  void initState() {
    super.initState();
    profile = PlayerProfile.load(widget.prefs);
  }

  void refreshProfile() => setState(() => profile = PlayerProfile.load(widget.prefs));

  @override
  Widget build(BuildContext context) {
    if (!profile.registered) {
      return AuthScreen(
        prefs: widget.prefs,
        arabic: widget.arabic,
        onRegistered: refreshProfile,
      );
    }
    return HomeScreen(
      prefs: widget.prefs,
      profile: profile,
      arabic: widget.arabic,
      setLanguage: widget.setLanguage,
      onProfileChanged: refreshProfile,
    );
  }
}

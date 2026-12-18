import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'game/game_state.dart';
import 'game/room_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  final prefs = await SharedPreferences.getInstance();
  runApp(SonIsikApp(game: GameState(prefs)));
}

class SonIsikApp extends StatelessWidget {
  const SonIsikApp({super.key, required this.game});
  final GameState game;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Son Işık',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(useMaterial3: true),
      home: RoomScreen(game: game),
    );
  }
}

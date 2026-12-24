import 'package:shared_preferences/shared_preferences.dart';

class PlayerProfile {
  PlayerProfile({
    required this.registered,
    required this.name,
    required this.coins,
    required this.xp,
    required this.wins,
    required this.losses,
    required this.matches,
    required this.avatar,
  });

  final bool registered;
  final String name;
  final int coins;
  final int xp;
  final int wins;
  final int losses;
  final int matches;
  final int avatar;

  int get level => 1 + xp ~/ 500;
  int get xpInLevel => xp % 500;

  static PlayerProfile load(SharedPreferences prefs) {
    return PlayerProfile(
      registered: prefs.getBool('registered') ?? false,
      name: prefs.getString('player_name') ?? '',
      coins: prefs.getInt('coins') ?? 500,
      xp: prefs.getInt('xp') ?? 0,
      wins: prefs.getInt('wins') ?? 0,
      losses: prefs.getInt('losses') ?? 0,
      matches: prefs.getInt('matches') ?? 0,
      avatar: prefs.getInt('avatar') ?? 0,
    );
  }

  static Future<PlayerProfile> register(
    SharedPreferences prefs,
    String name,
  ) async {
    await prefs.setBool('registered', true);
    await prefs.setString('player_name', name.trim());
    await prefs.setInt('coins', prefs.getInt('coins') ?? 500);
    await prefs.setInt('xp', prefs.getInt('xp') ?? 0);
    await prefs.setInt('wins', prefs.getInt('wins') ?? 0);
    await prefs.setInt('losses', prefs.getInt('losses') ?? 0);
    await prefs.setInt('matches', prefs.getInt('matches') ?? 0);
    return load(prefs);
  }

  static Future<PlayerProfile> recordResult(
    SharedPreferences prefs,
    bool? won,
  ) async {
    final profile = load(prefs);
    await prefs.setInt('matches', profile.matches + 1);
    await prefs.setInt('wins', profile.wins + (won == true ? 1 : 0));
    await prefs.setInt('losses', profile.losses + (won == false ? 1 : 0));
    await prefs.setInt('coins', profile.coins + (won == true ? 120 : 30));
    await prefs.setInt('xp', profile.xp + (won == true ? 180 : 60));
    await prefs.setString(
      'last_game',
      '${DateTime.now().millisecondsSinceEpoch}|${won == null ? 'draw' : won ? 'win' : 'loss'}',
    );
    return load(prefs);
  }

  static Future<void> logout(SharedPreferences prefs) async {
    await prefs.setBool('registered', false);
  }
}

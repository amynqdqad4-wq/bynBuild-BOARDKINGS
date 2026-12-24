import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/player_profile.dart';
import '../games/ludo_screen.dart';
import '../games/chess_screen.dart';
import '../games/domino_screen.dart';
import '../games/ronda_screen.dart';
import '../games/chkobba_screen.dart';
import '../games/rami_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.prefs,
    required this.profile,
    required this.arabic,
    required this.setLanguage,
    required this.onProfileChanged,
  });
  final SharedPreferences prefs;
  final PlayerProfile profile;
  final bool arabic;
  final ValueChanged<bool> setLanguage;
  final VoidCallback onProfileChanged;

  @override
  Widget build(BuildContext context) {
    final games = [
      _GameItem('LUDO', '♟', const Color(0xFF6D3BC6), (ctx) => LudoScreen(prefs: prefs, arabic: arabic)),
      _GameItem('CHESS', '♛', const Color(0xFF9C7A32), (ctx) => ChessScreen(prefs: prefs, arabic: arabic)),
      _GameItem('DOMINO', '••', const Color(0xFF2A7D73), (ctx) => DominoScreen(prefs: prefs, arabic: arabic)),
      _GameItem('RONDA', '◉', const Color(0xFF8A3B55), (ctx) => RondaScreen(prefs: prefs, arabic: arabic)),
      _GameItem('CHKOBBA', '♠', const Color(0xFF3A5D9C), (ctx) => ChkobbaScreen(prefs: prefs, arabic: arabic)),
      _GameItem('RAMI', 'A', const Color(0xFFB45235), (ctx) => RamiScreen(prefs: prefs, arabic: arabic)),
    ];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Row(
          children: [
            const Icon(Icons.workspace_premium_rounded, color: Color(0xFFD4AF37)),
            const SizedBox(width: 8),
            const Text('BOARD KINGS',
                style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.2)),
          ],
        ),
        actions: [
          IconButton(
            tooltip: arabic ? 'الإعدادات' : 'Settings',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => SettingsScreen(
                  prefs: prefs,
                  arabic: arabic,
                  setLanguage: setLanguage,
                  onProfileChanged: onProfileChanged,
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            _PlayerHeader(profile: profile, arabic: arabic),
            const SizedBox(height: 12),
            _StatsCard(profile: profile, prefs: prefs, arabic: arabic),
            const SizedBox(height: 18),
            Text(arabic ? 'الألعاب المميزة' : 'Featured Games',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            SizedBox(
              height: 180,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: 3,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (_, i) => SizedBox(
                  width: 260,
                  child: _GameCard(
                    item: games[i],
                    featured: true,
                    arabic: arabic,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: games[i].builder),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(arabic ? 'جميع الألعاب' : 'All Games',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: games.length,
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 220,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                mainAxisExtent: 188,
              ),
              itemBuilder: (_, i) => _GameCard(
                item: games[i],
                arabic: arabic,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: games[i].builder),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GameItem {
  const _GameItem(this.name, this.icon, this.color, this.builder);
  final String name;
  final String icon;
  final Color color;
  final WidgetBuilder builder;
}

class _PlayerHeader extends StatelessWidget {
  const _PlayerHeader({required this.profile, required this.arabic});
  final PlayerProfile profile;
  final bool arabic;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF242127), Color(0xFF17191E)],
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0x55D4AF37)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: const Color(0xFFD4AF37),
            child: Text(
              profile.avatar < 0
                  ? (profile.name.isEmpty
                  ? '?'
                  : profile.name.substring(0, 1).toUpperCase())
                  : ['♛', '♚', '♟', '♠', '♦', '♥'][profile.avatar % 6],
              style: const TextStyle(
                  color: Colors.black, fontSize: 24, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(profile.name,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                Text('${arabic ? 'المستوى' : 'Level'} ${profile.level}',
                    style: const TextStyle(color: Colors.white70)),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: profile.xpInLevel / 500,
                    minHeight: 6,
                    backgroundColor: Colors.black38,
                    color: const Color(0xFFD4AF37),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Column(
            children: [
              const Icon(Icons.monetization_on, color: Color(0xFFD4AF37)),
              Text('${profile.coins}',
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              Text('${profile.wins}W / ${profile.losses}L',
                  style: const TextStyle(fontSize: 11, color: Colors.white60)),
            ],
          ),
        ],
      ),
    );
  }

}

class _StatsCard extends StatelessWidget {
  const _StatsCard({
    required this.profile,
    required this.prefs,
    required this.arabic,
  });
  final PlayerProfile profile;
  final SharedPreferences prefs;
  final bool arabic;

  @override
  Widget build(BuildContext context) {
    final latest = prefs.getString('last_game');
    final result = latest?.split('|').last;
    final recent = result == 'win'
        ? (arabic ? 'فوز' : 'Win')
        : result == 'loss'
            ? (arabic ? 'خسارة' : 'Loss')
            : result == 'draw'
                ? (arabic ? 'تعادل' : 'Draw')
                : (arabic ? 'لا توجد مباريات بعد' : 'No matches yet');
    final achievement = profile.wins >= 10
        ? (arabic ? 'إنجاز: بطل الألعاب' : 'Achievement: Game Champion')
        : profile.wins >= 1
            ? (arabic ? 'إنجاز: أول فوز' : 'Achievement: First Win')
            : (arabic ? 'الإنجاز التالي: أول فوز' : 'Next achievement: First Win');
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: _Stat(
                    label: arabic ? 'المباريات' : 'Matches',
                    value: '${profile.matches}',
                  ),
                ),
                Expanded(
                  child: _Stat(
                    label: arabic ? 'الانتصارات' : 'Wins',
                    value: '${profile.wins}',
                  ),
                ),
                Expanded(
                  child: _Stat(
                    label: arabic ? 'الخبرة' : 'XP',
                    value: '${profile.xp}',
                  ),
                ),
              ],
            ),
            const Divider(height: 20),
            Text(
              '${arabic ? 'آخر نتيجة' : 'Last result'}: $recent',
              style: const TextStyle(color: Colors.white70),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                const Icon(Icons.emoji_events_outlined,
                    size: 18, color: Color(0xFFD4AF37)),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    achievement,
                    style: const TextStyle(color: Color(0xFFE7C76A)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              color: Color(0xFFE7C76A),
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12, color: Colors.white60),
          ),
        ],
      );
}

class _GameCard extends StatelessWidget {
  const _GameCard({
    required this.item,
    required this.arabic,
    required this.onTap,
    this.featured = false,
  });
  final _GameItem item;
  final bool arabic;
  final VoidCallback onTap;
  final bool featured;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [item.color, item.color.withOpacity(0.42)],
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0x44D4AF37)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(item.icon,
                  style: TextStyle(
                    fontSize: featured ? 48 : 38,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  )),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(item.name,
                      style: const TextStyle(
                          fontWeight: FontWeight.w900, color: Colors.white)),
                  Container(
                    decoration: const BoxDecoration(
                      color: Color(0xFFD4AF37),
                      shape: BoxShape.circle,
                    ),
                    padding: const EdgeInsets.all(7),
                    child: const Icon(Icons.play_arrow_rounded,
                        size: 19, color: Colors.black),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

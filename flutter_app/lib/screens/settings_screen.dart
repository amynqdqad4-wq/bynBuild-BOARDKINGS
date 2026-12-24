import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/player_profile.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    required this.prefs,
    required this.arabic,
    required this.setLanguage,
    required this.onProfileChanged,
  });
  final SharedPreferences prefs;
  final bool arabic;
  final ValueChanged<bool> setLanguage;
  final VoidCallback onProfileChanged;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late bool sounds;
  final passwordController = TextEditingController();
  int avatar = 0;

  @override
  void initState() {
    super.initState();
    sounds = widget.prefs.getBool('sounds') ?? true;
    avatar = widget.prefs.getInt('avatar') ?? 0;
  }

  Future<void> save() async {
    await widget.prefs.setBool('sounds', sounds);
  }

  @override
  void dispose() {
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final profile = PlayerProfile.load(widget.prefs);
    return Scaffold(
      appBar: AppBar(title: Text(widget.arabic ? 'الإعدادات' : 'Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _tile(Icons.language, widget.arabic ? 'اللغة' : 'Language',
              SegmentedButton<bool>(
                segments: const [
                  ButtonSegment(value: true, label: Text('العربية')),
                  ButtonSegment(value: false, label: Text('English')),
                ],
                selected: {widget.arabic},
                onSelectionChanged: (values) => widget.setLanguage(values.first),
              )),
          _tile(Icons.volume_up, widget.arabic ? 'الأصوات' : 'Sounds',
              Switch(value: sounds, onChanged: (v) async {
                setState(() => sounds = v);
                await save();
              })),
          ListTile(
            leading: const Icon(Icons.music_off, color: Color(0xFFD4AF37)),
            title: Text(widget.arabic ? 'الموسيقى' : 'Music'),
            subtitle: Text(widget.arabic
                ? 'غير متاحة في هذه النسخة لعدم تضمين ملفات صوتية.'
                : 'Unavailable in this build; no audio tracks are included.'),
          ),
          _tile(Icons.person, widget.arabic ? 'الحساب' : 'Account',
              Text(profile.name,
                  style: const TextStyle(fontWeight: FontWeight.bold))),
          const SizedBox(height: 8),
          Text(widget.arabic ? 'صورة اللاعب' : 'Player Avatar',
              style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 10,
            children: List.generate(6, (i) => InkWell(
              onTap: () async {
                setState(() => avatar = i);
                await widget.prefs.setInt('avatar', i);
                widget.onProfileChanged();
              },
              child: CircleAvatar(
                radius: 24,
                backgroundColor: avatar == i
                    ? const Color(0xFFD4AF37)
                    : const Color(0xFF25272D),
                foregroundColor: avatar == i
                    ? Colors.black
                    : const Color(0xFFE7C76A),
                child: Text(['♛', '♚', '♟', '♠', '♦', '♥'][i]),
              ),
            )),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: passwordController,
            obscureText: true,
            decoration: InputDecoration(
              labelText: widget.arabic
                  ? 'كلمة مرور جديدة'
                  : 'New local password',
              prefixIcon: const Icon(Icons.lock_outline),
            ),
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: () async {
              final password = passwordController.text.trim();
              if (password.length < 4) return;
              await widget.prefs.setString('password', password);
              passwordController.clear();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(widget.arabic
                        ? 'تم تحديث كلمة المرور المحلية'
                        : 'Local password updated'),
                  ),
                );
              }
            },
            child: Text(widget.arabic ? 'حفظ كلمة المرور' : 'Save Password'),
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: () async {
              await PlayerProfile.logout(widget.prefs);
              if (context.mounted) Navigator.pop(context);
              widget.onProfileChanged();
            },
            child: Text(widget.arabic ? 'تسجيل الخروج' : 'Log Out'),
          ),
          const SizedBox(height: 12),
          ListTile(
            leading: const Icon(Icons.privacy_tip_outlined),
            title: Text(widget.arabic ? 'سياسة الخصوصية' : 'Privacy Policy'),
            subtitle: Text(widget.arabic
                ? 'البيانات محفوظة محلياً على هذا الجهاز فقط.'
                : 'Data is stored locally on this device only.'),
          ),
        ],
      ),
    );
  }

  Widget _tile(IconData icon, String title, Widget trailing) {
    return Card(
      child: ListTile(
        leading: Icon(icon, color: const Color(0xFFD4AF37)),
        title: Text(title),
        trailing: trailing,
      ),
    );
  }
}

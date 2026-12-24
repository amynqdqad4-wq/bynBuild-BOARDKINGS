import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/player_profile.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({
    super.key,
    required this.prefs,
    required this.arabic,
    required this.onRegistered,
  });
  final SharedPreferences prefs;
  final bool arabic;
  final VoidCallback onRegistered;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final controller = TextEditingController();
  final passwordController = TextEditingController();
  bool loginMode = false;
  int avatar = 0;
  String? error;

  @override
  void initState() {
    super.initState();
    loginMode = widget.prefs.getString('player_name')?.isNotEmpty == true;
  }

  @override
  void dispose() {
    controller.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    final name = controller.text.trim();
    final password = passwordController.text;
    if (name.length < 2) {
      setState(() => error = widget.arabic
          ? 'اكتب اسماً من حرفين على الأقل'
          : 'Enter a name with at least 2 characters');
      return;
    }
    if (password.length < 4) {
      setState(() => error = widget.arabic
          ? 'اكتب كلمة مرور من 4 أحرف على الأقل'
          : 'Enter a password with at least 4 characters');
      return;
    }
    if (loginMode) {
      final savedName = widget.prefs.getString('player_name');
      final savedPassword = widget.prefs.getString('password');
      if (savedName != name || savedPassword != password) {
        setState(() => error = widget.arabic
            ? 'اسم المستخدم أو كلمة المرور غير صحيحة'
            : 'Incorrect player name or password');
        return;
      }
      await widget.prefs.setBool('registered', true);
      widget.onRegistered();
      return;
    }
    await widget.prefs.setString('password', password);
    await widget.prefs.setInt('avatar', avatar);
    await PlayerProfile.register(widget.prefs, name);
    widget.onRegistered();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.workspace_premium_rounded,
                      size: 86, color: Color(0xFFD4AF37)),
                  const SizedBox(height: 12),
                  const Text(
                    'BOARD KINGS',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 3,
                      color: Color(0xFFE7C76A),
                    ),
                  ),
                  Text(
                    widget.arabic ? 'Rule Every Game' : 'Rule Every Game',
                    style: const TextStyle(color: Colors.white70),
                  ),
                  const SizedBox(height: 36),
                  TextField(
                    controller: controller,
                    textAlign: widget.arabic ? TextAlign.right : TextAlign.left,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => submit(),
                    decoration: InputDecoration(
                      labelText: widget.arabic ? 'اسم اللاعب' : 'Player name',
                      prefixIcon: const Icon(Icons.person_outline),
                      filled: true,
                      fillColor: const Color(0xFF17191E),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: passwordController,
                    obscureText: true,
                    textAlign: widget.arabic ? TextAlign.right : TextAlign.left,
                    decoration: InputDecoration(
                      labelText: widget.arabic ? 'كلمة المرور المحلية' : 'Local password',
                      prefixIcon: const Icon(Icons.lock_outline),
                      filled: true,
                      fillColor: const Color(0xFF17191E),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                  if (!loginMode) ...[
                    const SizedBox(height: 14),
                    Text(widget.arabic ? 'اختر صورة اللاعب' : 'Choose avatar',
                        style: const TextStyle(color: Colors.white70)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 10,
                      children: List.generate(6, (i) => InkWell(
                        onTap: () => setState(() => avatar = i),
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
                  ],
                  if (error != null) ...[
                    const SizedBox(height: 8),
                    Text(error!, style: const TextStyle(color: Colors.redAccent)),
                  ],
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: FilledButton(
                      onPressed: submit,
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFFD4AF37),
                        foregroundColor: Colors.black,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: Text(
                        loginMode
                            ? (widget.arabic ? 'تسجيل الدخول' : 'Log In')
                            : (widget.arabic ? 'إنشاء الحساب' : 'Create Account'),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () => setState(() {
                      loginMode = !loginMode;
                      error = null;
                    }),
                    child: Text(loginMode
                        ? (widget.arabic ? 'إنشاء حساب جديد' : 'Create a new account')
                        : (widget.arabic ? 'لدي حساب محلي' : 'I have a local account')),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

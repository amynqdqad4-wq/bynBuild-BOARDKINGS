import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:board_kings/models/player_profile.dart';
import 'package:board_kings/games/chkobba_engine.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('profile starts with a local economy', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final profile = PlayerProfile.load(prefs);
    expect(profile.registered, false);
    expect(profile.coins, 500);
    expect(profile.level, 1);
  });

  test('register and record win update profile', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await PlayerProfile.register(prefs, 'King');
    final won = await PlayerProfile.recordResult(prefs, true);
    expect(won.name, 'King');
    expect(won.matches, 1);
    expect(won.wins, 1);
    expect(won.coins, 620);
    expect(won.xp, 180);
  });

  test('draw does not add win or loss', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await PlayerProfile.register(prefs, 'King');
    final profile = await PlayerProfile.recordResult(prefs, null);
    expect(profile.matches, 1);
    expect(profile.wins, 0);
    expect(profile.losses, 0);
  });

  test('logout keeps the saved profile data', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await PlayerProfile.register(prefs, 'King');
    await PlayerProfile.logout(prefs);
    expect(PlayerProfile.load(prefs).registered, false);
    expect(PlayerProfile.load(prefs).name, 'King');
  });

  test('Chkobba switches to the opponent when the first hand is empty', () {
    expect(
      ChkobbaTurnEngine.nextTurn(
        currentTurn: 0,
        handCounts: const [0, 3],
      ),
      1,
    );
  });

  test('Chkobba keeps the remaining player active until both hands are empty', () {
    expect(
      ChkobbaTurnEngine.nextTurn(
        currentTurn: 1,
        handCounts: const [0, 2],
      ),
      1,
    );
    expect(
      ChkobbaTurnEngine.nextTurn(
        currentTurn: 1,
        handCounts: const [0, 0],
      ),
      -1,
    );
  });

  test('Chkobba deals a new round only when both hands are empty', () {
    expect(
      ChkobbaTurnEngine.shouldDealNewRound(const [0, 0], 24),
      true,
    );
    expect(
      ChkobbaTurnEngine.shouldDealNewRound(const [0, 2], 24),
      false,
    );
  });

  test('Chkobba round ends when both hands and deck are exhausted', () {
    expect(
      ChkobbaTurnEngine.isRoundOver(const [0, 0], 0),
      true,
    );
    expect(
      ChkobbaTurnEngine.isRoundOver(const [0, 0], 6),
      false,
    );
  });
}

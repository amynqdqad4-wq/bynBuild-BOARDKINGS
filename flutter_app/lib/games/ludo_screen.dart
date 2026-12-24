import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/player_profile.dart';

class LudoScreen extends StatefulWidget {
  const LudoScreen({super.key, required this.prefs, required this.arabic});
  final SharedPreferences prefs;
  final bool arabic;

  @override
  State<LudoScreen> createState() => _LudoScreenState();
}

class _LudoScreenState extends State<LudoScreen> {
  int playerCount = 4;
  int turn = 0;
  int dice = 1;
  bool diceRolled = false;
  bool finished = false;
  final random = Random();
  late List<List<int>> pieces;

  static const colors = [
    Color(0xFFE53935),
    Color(0xFF1E88E5),
    Color(0xFF43A047),
    Color(0xFFFDD835),
  ];

  @override
  void initState() {
    super.initState();
    reset();
  }

  void reset() {
    playerCount = playerCount.clamp(2, 4).toInt();
    pieces = List.generate(playerCount, (_) => List.filled(4, -1));
    turn = 0;
    dice = 1;
    diceRolled = false;
    finished = false;
  }

  int startFor(int player) => player * 13 % 52;

  int absolutePosition(int player, int relative) {
    if (relative < 0) return -1;
    if (relative > 51) return 52 + relative - 51;
    return (startFor(player) + relative) % 52;
  }

  void roll() {
    if (finished || diceRolled) return;
    if (widget.prefs.getBool('sounds') ?? true) {
      SystemSound.play(SystemSoundType.click);
    }
    setState(() {
      dice = random.nextInt(6) + 1;
      diceRolled = true;
    });
    final canMove = pieces[turn].any((p) {
      if (p < 0) return dice == 6;
      return p + dice <= 57;
    });
    if (!canMove) {
      Future.delayed(const Duration(milliseconds: 650), nextTurn);
    }
  }

  void movePiece(int piece) {
    if (!diceRolled || finished) return;
    final value = pieces[turn][piece];
    if (value < 0) {
      if (dice != 6) return;
      pieces[turn][piece] = 0;
    } else {
      if (value + dice > 57) return;
      pieces[turn][piece] = value + dice;
    }

    final newValue = pieces[turn][piece];
    if (newValue <= 51) {
      final pos = absolutePosition(turn, newValue);
      for (int p = 0; p < playerCount; p++) {
        if (p == turn) continue;
        for (int q = 0; q < 4; q++) {
          final enemy = pieces[p][q];
          if (enemy >= 0 &&
              enemy <= 51 &&
              absolutePosition(p, enemy) == pos) {
            pieces[p][q] = -1;
          }
        }
      }
    }

    if (pieces[turn].every((p) => p == 57)) {
      finished = true;
      diceRolled = false;
      PlayerProfile.recordResult(widget.prefs, turn == 0);
      setState(() {});
      return;
    }

    setState(() => diceRolled = false);
    if (dice != 6) nextTurn();
  }

  void nextTurn() {
    if (!mounted) return;
    setState(() {
      turn = (turn + 1) % playerCount;
      diceRolled = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final labels = [
      widget.arabic ? 'الأحمر' : 'Red',
      widget.arabic ? 'الأزرق' : 'Blue',
      widget.arabic ? 'الأخضر' : 'Green',
      widget.arabic ? 'الأصفر' : 'Yellow',
    ];
    return Scaffold(
      appBar: AppBar(
        title: const Text('LUDO'),
        actions: [
          IconButton(
            onPressed: () => setState(reset),
            icon: const Icon(Icons.refresh),
            tooltip: widget.arabic ? 'إعادة' : 'Reset',
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: SegmentedButton<int>(
                segments: const [
                  ButtonSegment(value: 2, label: Text('2')),
                  ButtonSegment(value: 3, label: Text('3')),
                  ButtonSegment(value: 4, label: Text('4')),
                ],
                selected: {playerCount},
                onSelectionChanged: (v) => setState(() {
                  playerCount = v.first;
                  reset();
                }),
              ),
            ),
            Expanded(
              child: AspectRatio(
                aspectRatio: 1,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1E7CF),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: GridView.builder(
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 15),
                      itemCount: 225,
                      itemBuilder: (_, index) {
                        final row = index ~/ 15;
                        final col = index % 15;
                        Color? color;
                        if (row < 6 && col < 6) color = colors[0].withOpacity(.75);
                        if (row < 6 && col >= 9) color = colors[1].withOpacity(.75);
                        if (row >= 9 && col < 6) color = colors[2].withOpacity(.75);
                        if (row >= 9 && col >= 9) color = colors[3].withOpacity(.75);
                        if (row >= 6 && row <= 8 && col >= 6 && col <= 8) {
                          color = const Color(0xFF262626);
                        }
                        if ((row == 7 && col >= 1 && col <= 13) ||
                            (col == 7 && row >= 1 && row <= 13)) {
                          color = const Color(0xFFE5D49D);
                        }
                        final occupants = <Widget>[];
                        for (int p = 0; p < playerCount; p++) {
                          for (int q = 0; q < 4; q++) {
                            final relative = pieces[p][q];
                            if (relative >= 0 && relative <= 51) {
                              final pos = absolutePosition(p, relative);
                              final trackRow = (pos ~/ 13) % 15;
                              final trackCol = pos % 13;
                              if (row == trackRow + 1 &&
                                  col == trackCol + 1) {
                                occupants.add(GestureDetector(
                                  onTap: () => movePiece(q),
                                  child: Container(
                                    width: 8,
                                    height: 8,
                                    decoration: BoxDecoration(
                                      color: colors[p],
                                      shape: BoxShape.circle,
                                      border: Border.all(color: Colors.white, width: 1),
                                    ),
                                  ),
                                ));
                              }
                            }
                            if (relative < 0 && row < 6 && col < 6 && p == 0 ||
                                relative < 0 && row < 6 && col >= 9 && p == 1 ||
                                relative < 0 && row >= 9 && col < 6 && p == 2 ||
                                relative < 0 && row >= 9 && col >= 9 && p == 3) {
                              final anchorRow = p == 0 || p == 1 ? 3 : 11;
                              final anchorCol = p == 0 || p == 2 ? 3 : 11;
                              if (row == anchorRow && col == anchorCol) {
                                occupants.add(GestureDetector(
                                  onTap: () => movePiece(q),
                                  child: Container(
                                    width: 9,
                                    height: 9,
                                    decoration: BoxDecoration(
                                      color: colors[p],
                                      shape: BoxShape.circle,
                                      border: Border.all(color: Colors.white),
                                    ),
                                  ),
                                ));
                              }
                            }
                          }
                        }
                        return Container(
                          margin: const EdgeInsets.all(.25),
                          decoration: BoxDecoration(
                            color: color ?? const Color(0xFFF8F1DF),
                            border: Border.all(
                                color: Colors.black12, strokeAlign: BorderSide.strokeAlignInside),
                          ),
                          child: occupants.isEmpty
                              ? null
                              : Stack(alignment: Alignment.center, children: occupants),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text('${widget.arabic ? 'دور' : 'Turn'}: ${labels[turn]}',
                style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            FilledButton.icon(
              onPressed: diceRolled ? null : roll,
              icon: const Icon(Icons.casino),
              label: Text(diceRolled
                  ? '$dice'
                  : (widget.arabic ? 'ارمِ النرد' : 'Roll Dice')),
            ),
            if (diceRolled)
              Wrap(
                alignment: WrapAlignment.center,
                children: List.generate(4, (i) => Padding(
                      padding: const EdgeInsets.all(3),
                      child: OutlinedButton(
                        onPressed: () => movePiece(i),
                        child: Text('${widget.arabic ? 'قطعة' : 'Piece'} ${i + 1}'),
                      ),
                    )),
              ),
            if (finished)
              Padding(
                padding: const EdgeInsets.all(8),
                child: Text(
                  '${labels[turn]} ${widget.arabic ? 'فاز!' : 'wins!'}',
                  style: const TextStyle(
                      color: Color(0xFFD4AF37),
                      fontSize: 22,
                      fontWeight: FontWeight.bold),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

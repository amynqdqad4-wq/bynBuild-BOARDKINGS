import 'dart:math';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/player_profile.dart';

class DominoScreen extends StatefulWidget {
  const DominoScreen({super.key, required this.prefs, required this.arabic});
  final SharedPreferences prefs;
  final bool arabic;

  @override
  State<DominoScreen> createState() => _DominoScreenState();
}

class _DominoScreenState extends State<DominoScreen> {
  late List<List<List<int>>> hands;
  late List<List<int>> table;
  late List<List<int>> stock;
  int players = 2;
  int turn = 0;
  bool finished = false;
  String message = '';
  int consecutivePasses = 0;

  @override
  void initState() {
    super.initState();
    reset();
  }

  void reset() {
    final deck = <List<int>>[];
    for (int a = 0; a <= 6; a++) {
      for (int b = a; b <= 6; b++) {
        deck.add([a, b]);
      }
    }
    deck.shuffle(Random());
    hands = List.generate(players, (_) => []);
    int index = 0;
    for (int i = 0; i < players * 7; i++) {
      hands[i % players].add(deck[index++]);
    }
    stock = deck.sublist(index);
    table = [];
    turn = 0;
    final starter = hands.asMap().entries.fold<MapEntry<int, int>?>(null,
        (best, e) {
      final index = e.value.indexWhere((t) => t[0] == 6 && t[1] == 6);
      if (index >= 0) return MapEntry(e.key, index);
      return best;
    });
    if (starter != null) {
      turn = starter.key;
      table.add(hands[turn].removeAt(starter.value));
    }
    finished = false;
    message = '';
    consecutivePasses = 0;
  }

  int leftEnd() => table.first.first;
  int rightEnd() => table.last.last;

  bool canPlay(List<int> tile) =>
      table.isEmpty ||
      tile[0] == leftEnd() ||
      tile[1] == leftEnd() ||
      tile[0] == rightEnd() ||
      tile[1] == rightEnd();

  void playTile(int handIndex) {
    if (finished) return;
    final tile = hands[turn][handIndex];
    if (!canPlay(tile)) return;

    setState(() {
      hands[turn].removeAt(handIndex);
      if (table.isEmpty) {
        table.add(tile);
      } else if (tile[1] == leftEnd()) {
        table.insert(0, [tile[1], tile[0]]);
      } else if (tile[0] == leftEnd()) {
        table.insert(0, tile);
      } else if (tile[0] == rightEnd()) {
        table.add(tile);
      } else if (tile[1] == rightEnd()) {
        table.add([tile[1], tile[0]]);
      }

      if (hands[turn].isEmpty) {
        finished = true;
        message = '${widget.arabic ? 'فاز اللاعب' : 'Player'} ${turn + 1}';
        PlayerProfile.recordResult(
            widget.prefs, turn == 0);
      } else {
        consecutivePasses = 0;
        nextTurn();
      }
    });
  }

  void nextTurn() {
    turn = (turn + 1) % players;
  }

  void passTurn() {
    if (finished) return;
    setState(() {
      if (stock.isNotEmpty) {
        hands[turn].add(stock.removeAt(0));
      }
      consecutivePasses++;
      if (stock.isEmpty && consecutivePasses >= players) {
        final pipTotals = hands
            .map((hand) => hand.fold<int>(0, (sum, tile) => sum + tile[0] + tile[1]))
            .toList();
        final bestScore = pipTotals.reduce((a, b) => a < b ? a : b);
        final winner = pipTotals.indexOf(bestScore);
        finished = true;
        message = '${widget.arabic ? 'انتهت الجولة - الفائز اللاعب' : 'Blocked game - Player'} ${winner + 1} (${widget.arabic ? 'النقاط' : 'pips'}: $bestScore)';
        PlayerProfile.recordResult(widget.prefs, winner == 0);
        return;
      }
      nextTurn();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('DOMINO'),
        actions: [
          IconButton(onPressed: () => setState(reset), icon: const Icon(Icons.refresh)),
        ],
      ),
      body: Column(
        children: [
          const SizedBox(height: 8),
          SegmentedButton<int>(
            segments: const [
              ButtonSegment(value: 2, label: Text('2')),
              ButtonSegment(value: 4, label: Text('4')),
            ],
            selected: {players},
            onSelectionChanged: (v) => setState(() {
              players = v.first;
              reset();
            }),
          ),
          const SizedBox(height: 16),
          Expanded(
            flex: 2,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              reverse: widget.arabic,
              padding: const EdgeInsets.all(16),
              child: Row(
                children: table.map((tile) => Container(
                      margin: const EdgeInsets.all(4),
                      width: 62,
                      height: 96,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.black54),
                      ),
                      child: Column(
                        children: [
                          Expanded(child: Center(child: Text('${tile[0]}',
                              style: const TextStyle(
                                  color: Colors.black,
                                  fontSize: 30,
                                  fontWeight: FontWeight.bold)))),
                          const Divider(color: Colors.black),
                          Expanded(child: Center(child: Text('${tile[1]}',
                              style: const TextStyle(
                                  color: Colors.black,
                                  fontSize: 30,
                                  fontWeight: FontWeight.bold)))),
                        ],
                      ),
                    )).toList(),
              ),
            ),
          ),
          Text('${widget.arabic ? 'دور اللاعب' : 'Turn'} ${turn + 1}',
              style: const TextStyle(
                  color: Color(0xFFD4AF37),
                  fontWeight: FontWeight.bold)),
          TextButton.icon(
            onPressed: !hands[turn].any(canPlay) ? passTurn : null,
            icon: const Icon(Icons.skip_next),
            label: Text(widget.arabic ? 'تمرر/اسحب' : 'Pass / Draw'),
          ),
          if (message.isNotEmpty)
            Text(message,
                style: const TextStyle(
                    fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(12),
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 74,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                mainAxisExtent: 112,
              ),
              itemCount: hands[turn].length,
              itemBuilder: (_, i) {
                final tile = hands[turn][i];
                final playable = canPlay(tile);
                return Opacity(
                  opacity: playable ? 1 : .45,
                  child: InkWell(
                    onTap: playable ? () => playTile(i) : null,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                            color: playable
                                ? const Color(0xFFD4AF37)
                                : Colors.black54,
                            width: playable ? 3 : 1),
                      ),
                      child: Column(
                        children: [
                          Expanded(child: Center(child: Text('${tile[0]}',
                              style: const TextStyle(
                                  color: Colors.black, fontSize: 24))),
                          ),
                          const Divider(color: Colors.black),
                          Expanded(child: Center(child: Text('${tile[1]}',
                              style: const TextStyle(
                                  color: Colors.black, fontSize: 24))),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

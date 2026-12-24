import 'dart:math';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/player_profile.dart';

class RondaScreen extends StatefulWidget {
  const RondaScreen({super.key, required this.prefs, required this.arabic});
  final SharedPreferences prefs;
  final bool arabic;

  @override
  State<RondaScreen> createState() => _RondaScreenState();
}

class _RondaScreenState extends State<RondaScreen> {
  int players = 2;
  int turn = 0;
  late List<List<_Card>> hands;
  late List<_Card> table;
  late List<_Card> stock;
  final scores = [0, 0, 0, 0];

  @override
  void initState() {
    super.initState();
    reset();
  }

  void reset() {
    for (int i = 0; i < scores.length; i++) {
      scores[i] = 0;
    }
    final deck = <_Card>[];
    for (final suit in const ['♠', '♥', '♦', '♣']) {
      for (int r = 1; r <= 10; r++) {
        deck.add(_Card(r, suit));
      }
    }
    deck.shuffle(Random());
    hands = List.generate(players, (_) => []);
    for (int i = 0; i < players * 3; i++) {
      hands[i % players].add(deck.removeAt(0));
    }
    table = deck.take(4).toList();
    deck.removeRange(0, 4);
    stock = deck;
    turn = 0;
  }

  void play(int index) {
    final card = hands[turn][index];
    hands[turn].removeAt(index);
    final captureIndex = table.indexWhere((t) => t.rank == card.rank);
    if (captureIndex >= 0) {
      scores[turn] += 1;
      table.removeAt(captureIndex);
    } else {
      table.add(card);
    }

    setState(() {});
    if (hands.every((h) => h.isEmpty)) {
      if (stock.isNotEmpty) {
        for (int i = 0; i < players; i++) {
          if (stock.isEmpty) break;
          final count = stock.length >= 3 ? 3 : stock.length;
          if (stock.length == 1) {
            hands[i].add(stock.removeAt(0));
          } else {
            final dealt = stock.take(count).toList();
            hands[i].addAll(dealt);
            stock.removeRange(0, count);
          }
        }
        setState(() {});
      } else {
        showDialog(
          context: context,
          builder: (_) => AlertDialog(
            title: Text(widget.arabic ? 'انتهت الجولة' : 'Round Over'),
            content: Text('${widget.arabic ? 'النقاط' : 'Scores'}: ${scores.join(' - ')}'),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  final winner = scores.indexOf(scores.reduce(max));
                  PlayerProfile.recordResult(
                    widget.prefs,
                    winner == 0 ? true : false,
                  );
                  setState(reset);
                },
                child: Text(widget.arabic ? 'جولة جديدة' : 'New Round'),
              )
            ],
          ),
        );
      }
    } else {
      turn = (turn + 1) % players;
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('RONDA'),
        actions: [
          IconButton(onPressed: () => setState(reset), icon: const Icon(Icons.refresh)),
        ],
      ),
      body: Column(
        children: [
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
          const SizedBox(height: 12),
          Text('${widget.arabic ? 'النقاط' : 'Scores'}: ${scores.take(players).join(' - ')}',
              style: const TextStyle(
                  color: Color(0xFFD4AF37), fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Expanded(
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: table.map((card) => _playingCard(card)).toList(),
            ),
          ),
          Text('${widget.arabic ? 'دور اللاعب' : 'Player'} ${turn + 1}',
              style: const TextStyle(fontWeight: FontWeight.bold)),
          Expanded(
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: List.generate(
                hands[turn].length,
                (i) => InkWell(
                  onTap: () => play(i),
                  child: _playingCard(hands[turn][i]),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _playingCard(_Card card) => Container(
        width: 76,
        height: 112,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.black26),
        ),
        child: Center(
          child: Text('${card.rank}\n${card.suit}',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: card.suit == '♥' || card.suit == '♦'
                    ? Colors.red
                    : Colors.black,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              )),
        ),
      );
}

class _Card {
  _Card(this.rank, this.suit);
  final int rank;
  final String suit;
}

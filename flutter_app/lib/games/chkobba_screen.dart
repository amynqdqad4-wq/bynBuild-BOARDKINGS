import 'dart:math';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/player_profile.dart';
import 'chkobba_engine.dart';

class ChkobbaScreen extends StatefulWidget {
  const ChkobbaScreen({super.key, required this.prefs, required this.arabic});
  final SharedPreferences prefs;
  final bool arabic;

  @override
  State<ChkobbaScreen> createState() => _ChkobbaScreenState();
}

class _ChkobbaScreenState extends State<ChkobbaScreen> {
  int turn = 0;
  final scores = [0, 0];
  late List<List<_Card>> hands;
  late List<_Card> deck;
  late List<_Card> table;
  late List<_Card> captured;

  @override
  void initState() {
    super.initState();
    reset();
  }

  void reset() {
    deck = [];
    for (final suit in const ['♠', '♥', '♦', '♣']) {
      for (int rank = 1; rank <= 10; rank++) {
        deck.add(_Card(rank, suit));
      }
    }
    deck.shuffle(Random());
    hands = [deck.take(3).toList(), []];
    deck.removeRange(0, 3);
    hands[1].addAll(deck.take(3));
    deck.removeRange(0, 3);
    table = deck.take(4).toList();
    deck.removeRange(0, 4);
    captured = [];
    turn = 0;
    scores[0] = 0;
    scores[1] = 0;
    turn = 0;
  }

  List<_Card> get hand => hands[turn];

  int value(_Card card) => card.rank;

  void play(int index) {
    final card = hand[index];
    hand.removeAt(index);
    final captures = <_Card>[];
    final exact = table.where((c) => value(c) == value(card)).toList();
    if (exact.isNotEmpty) {
      captures.addAll(exact);
    } else {
      final target = value(card);
      List<_Card>? best;
      for (int mask = 1; mask < (1 << table.length); mask++) {
        int sum = 0;
        final set = <_Card>[];
        for (int i = 0; i < table.length; i++) {
          if ((mask & (1 << i)) != 0) {
            sum += value(table[i]);
            set.add(table[i]);
          }
        }
        if (sum == target) {
          if (best == null || set.length > best.length) best = set;
        }
      }
      if (best != null) captures.addAll(best);
    }
    for (final c in captures) {
      table.remove(c);
      captured.add(c);
    }
    if (captures.isEmpty) {
      table.add(card);
    } else {
      captured.add(card);
    }
    scores[turn] += captures.length + (card.rank == 7 ? 1 : 0);
    if (captures.isNotEmpty && table.isEmpty) scores[turn] += 1;
    setState(() {});

    final handCounts = hands.map((h) => h.length).toList();
    if (ChkobbaTurnEngine.shouldDealNewRound(handCounts, deck.length)) {
      for (int i = 0; i < 2; i++) {
        final dealt = deck.take(3).toList();
        hands[i].addAll(dealt);
        deck.removeRange(0, dealt.length);
      }
      turn = 0;
    } else if (ChkobbaTurnEngine.isRoundOver(handCounts, deck.length)) {
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: Text(widget.arabic ? 'انتهت الجولة' : 'Round Over'),
          content: Text('${widget.arabic ? 'النتيجة' : 'Scores'}: ${scores.join(' - ')}'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                PlayerProfile.recordResult(widget.prefs, scores[0] >= scores[1]);
                setState(reset);
              },
              child: Text(widget.arabic ? 'جولة جديدة' : 'New Round'),
            )
          ],
        ),
      );
    } else {
      turn = ChkobbaTurnEngine.nextTurn(
        currentTurn: turn,
        handCounts: handCounts,
      );
      if (turn < 0) {
        showDialog(
          context: context,
          builder: (_) => AlertDialog(
            title: Text(widget.arabic ? 'انتهت الجولة' : 'Round Over'),
            content:
                Text('${widget.arabic ? 'النتيجة' : 'Scores'}: ${scores.join(' - ')}'),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  PlayerProfile.recordResult(
                      widget.prefs, scores[0] >= scores[1]);
                  setState(reset);
                },
                child: Text(widget.arabic ? 'جولة جديدة' : 'New Round'),
              )
            ],
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('CHKOBBA'),
        actions: [
          IconButton(onPressed: () => setState(reset), icon: const Icon(Icons.refresh)),
        ],
      ),
      body: Column(
        children: [
          const SizedBox(height: 16),
          Text(
              '${widget.arabic ? 'النقاط' : 'Scores'}: ${scores.join(' - ')}'
              '  |  ${widget.arabic ? 'دور اللاعب' : 'Player'} ${turn + 1}',
              style: const TextStyle(
                  color: Color(0xFFD4AF37),
                  fontSize: 18,
                  fontWeight: FontWeight.bold)),
          Expanded(
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: table.map(_card).toList(),
            ),
          ),
          Text(widget.arabic ? 'اوراقك' : 'Your Cards'),
          Expanded(
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: List.generate(
                hand.length,
                (i) => InkWell(
                  onTap: () => play(i),
                  child: _card(hand[i]),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _card(_Card card) => Container(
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

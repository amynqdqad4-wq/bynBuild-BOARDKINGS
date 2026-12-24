import 'dart:math';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/player_profile.dart';

class RamiScreen extends StatefulWidget {
  const RamiScreen({super.key, required this.prefs, required this.arabic});
  final SharedPreferences prefs;
  final bool arabic;

  @override
  State<RamiScreen> createState() => _RamiScreenState();
}

class _RamiScreenState extends State<RamiScreen> {
  late List<_RamiCard> deck;
  late List<_RamiCard> hand;
  late List<_RamiCard> discard;
  int meldedScore = 0;
  bool drew = false;
  bool finished = false;
  int turn = 0;

  @override
  void initState() {
    super.initState();
    reset();
  }

  void reset() {
    deck = [];
    const suits = ['♠', '♥', '♦', '♣'];
    for (final suit in suits) {
      for (int rank = 1; rank <= 13; rank++) {
        deck.add(_RamiCard(rank, suit));
      }
    }
    deck.shuffle(Random());
    hand = deck.take(10).toList();
    deck.removeRange(0, 10);
    discard = [];
    meldedScore = 0;
    drew = false;
    finished = false;
    turn = 0;
  }

  void draw() {
    if (drew || finished) return;
    setState(() {
      if (deck.isNotEmpty) {
        hand.add(deck.removeAt(0));
      } else if (discard.isNotEmpty) {
        hand.add(discard.removeAt(discard.length - 1));
      }
      drew = true;
    });
  }

  bool validMeld(List<_RamiCard> cards) {
    if (cards.length < 3) return false;
    final ranks = cards.map((c) => c.rank).toList();
    final suits = cards.map((c) => c.suit).toSet();
    final sameRank = ranks.toSet().length == 1;
    if (sameRank && cards.length <= 4) return true;
    if (suits.length != 1) return false;
    ranks.sort();
    for (int i = 1; i < ranks.length; i++) {
      if (ranks[i] != ranks[i - 1] + 1) return false;
    }
    return true;
  }

  void meldSelected() {
    if (!drew || finished) return;
    final selected = hand.where((c) => c.selected).toList();
    if (!validMeld(selected)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.arabic
              ? 'اختر 3 بطاقات على الأقل لتكوين مجموعة أو سلسلة'
              : 'Select at least 3 cards to form a set or run'),
        ),
      );
      return;
    }
    setState(() {
      meldedScore += selected.length * 10;
      hand.removeWhere((c) => c.selected);
      for (final c in selected) c.selected = false;
    });
  }

  void discardCard(int index) {
    if (!drew || finished) return;
    setState(() {
      final card = hand.removeAt(index);
      card.selected = false;
      discard.add(card);
      if (hand.isEmpty) {
        finished = true;
        meldedScore += 100;
        PlayerProfile.recordResult(widget.prefs, true);
      } else {
        drew = false;
        turn = (turn + 1) % 2;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('RAMI'),
        actions: [
          IconButton(onPressed: () => setState(reset), icon: const Icon(Icons.refresh)),
        ],
      ),
      body: Column(
        children: [
          const SizedBox(height: 10),
          Text('${widget.arabic ? 'النقاط' : 'Score'}: $meldedScore',
              style: const TextStyle(
                  color: Color(0xFFD4AF37),
                  fontWeight: FontWeight.bold,
                  fontSize: 18)),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              FilledButton.icon(
                onPressed: draw,
                icon: const Icon(Icons.add),
                label: Text(widget.arabic ? 'سحب' : 'Draw'),
              ),
              const SizedBox(width: 10),
              OutlinedButton(
                onPressed: drew ? meldSelected : null,
                child: Text(widget.arabic ? 'رمي مجموعة' : 'Meld'),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(widget.arabic ? 'اضغط بطاقة لتحديدها ثم اضغط رمي مجموعة' :
              'Tap cards to select, then tap Meld'),
          Text('${widget.arabic ? 'دور اللاعب' : 'Player'} ${turn + 1}',
              style: const TextStyle(
                  color: Color(0xFFD4AF37), fontWeight: FontWeight.bold)),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(12),
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 74,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                mainAxisExtent: 112,
              ),
              itemCount: hand.length,
              itemBuilder: (_, i) {
                final card = hand[i];
                return GestureDetector(
                  onTap: () => setState(() => card.selected = !card.selected),
                  onLongPress: () => discardCard(i),
                  child: Container(
                    decoration: BoxDecoration(
                      color: card.selected
                          ? const Color(0xFFD4AF37)
                          : Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                          color: card.selected
                              ? Colors.white
                              : Colors.black26,
                          width: card.selected ? 3 : 1),
                    ),
                    child: Center(
                      child: Text('${_rankName(card.rank)}\n${card.suit}',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: card.suit == '♥' || card.suit == '♦'
                                ? Colors.red
                                : Colors.black,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          )),
                    ),
                  ),
                );
              },
            ),
          ),
          if (finished)
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text(widget.arabic ? 'انتهت الجولة!' : 'Round complete!',
                  style: const TextStyle(
                      color: Color(0xFFD4AF37),
                      fontSize: 22,
                      fontWeight: FontWeight.bold)),
            ),
        ],
      ),
    );
  }

  String _rankName(int rank) {
    if (rank == 1) return 'A';
    if (rank == 11) return 'J';
    if (rank == 12) return 'Q';
    if (rank == 13) return 'K';
    return '$rank';
  }
}

class _RamiCard {
  _RamiCard(this.rank, this.suit);
  final int rank;
  final String suit;
  bool selected = false;
}

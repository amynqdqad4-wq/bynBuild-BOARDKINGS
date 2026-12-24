import 'package:flutter/material.dart';
import 'dart:math';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/player_profile.dart';

class ChessScreen extends StatefulWidget {
  const ChessScreen({super.key, required this.prefs, required this.arabic});
  final SharedPreferences prefs;
  final bool arabic;

  @override
  State<ChessScreen> createState() => _ChessScreenState();
}

class _ChessPiece {
  _ChessPiece(this.type, this.white);
  String type;
  final bool white;
  bool moved = false;
}

class _ChessScreenState extends State<ChessScreen> {
  late List<List<_ChessPiece?>> board;
  bool whiteTurn = true;
  int? selectedRow;
  int? selectedCol;
  bool vsComputer = false;
  String status = '';
  bool finished = false;
  List<int>? enPassantTarget;
  int difficulty = 2;
  final random = Random();

  @override
  void initState() {
    super.initState();
    reset();
  }

  void reset() {
    board = List.generate(8, (_) => List<_ChessPiece?>.filled(8, null));
    const back = ['r', 'n', 'b', 'q', 'k', 'b', 'n', 'r'];
    for (int c = 0; c < 8; c++) {
      board[0][c] = _ChessPiece(back[c], false);
      board[1][c] = _ChessPiece('p', false);
      board[6][c] = _ChessPiece('p', true);
      board[7][c] = _ChessPiece(back[c], true);
    }
    whiteTurn = true;
    selectedRow = null;
    selectedCol = null;
    status = '';
    finished = false;
    enPassantTarget = null;
  }

  bool inBounds(int r, int c) => r >= 0 && r < 8 && c >= 0 && c < 8;

  bool canAttack(int fr, int fc, int tr, int tc) {
    final p = board[fr][fc];
    if (p == null) return false;
    final dr = tr - fr;
    final dc = tc - fc;
    switch (p.type) {
      case 'p':
        return dr == (p.white ? -1 : 1) && dc.abs() == 1;
      case 'n':
        return (dr.abs() == 2 && dc.abs() == 1) ||
            (dr.abs() == 1 && dc.abs() == 2);
      case 'b':
        return dr.abs() == dc.abs();
      case 'r':
        return dr == 0 || dc == 0;
      case 'q':
        return dr == 0 || dc == 0 || dr.abs() == dc.abs();
      case 'k':
        return dr.abs() <= 1 && dc.abs() <= 1;
    }
    return false;
  }

  bool pathClear(int fr, int fc, int tr, int tc) {
    final dr = tr.compareTo(fr);
    final dc = tc.compareTo(fc);
    int r = fr + dr;
    int c = fc + dc;
    while (r != tr || c != tc) {
      if (board[r][c] != null) return false;
      r += dr;
      c += dc;
    }
    return true;
  }

  bool pseudoLegal(int fr, int fc, int tr, int tc) {
    if (!inBounds(fr, fc) || !inBounds(tr, tc) || (fr == tr && fc == tc)) {
      return false;
    }
    final p = board[fr][fc];
    if (p == null || p.white != whiteTurn) return false;
    final target = board[tr][tc];
    if (target != null && (target.white == p.white || target.type == 'k')) {
      return false;
    }
    if (p.type == 'p') {
      final dir = p.white ? -1 : 1;
      if (fc == tc && target == null) {
        if (tr == fr + dir) return true;
        if (!p.moved &&
            tr == fr + 2 * dir &&
            board[fr + dir][fc] == null) {
          return true;
        }
      }
      if (fc == tc || tr != fr + dir) return false;
      if (target != null) return target.white != p.white;
      return enPassantTarget != null &&
          enPassantTarget![0] == tr &&
          enPassantTarget![1] == tc &&
          board[fr][tc]?.type == 'p' &&
          board[fr][tc]?.white != p.white;
    }
    if (p.type == 'k' && (tc - fc).abs() == 2) {
      final row = fr;
      if (p.moved || tr != row) return false;
      final right = tc > fc;
      final rookCol = right ? 7 : 0;
      final rook = board[row][rookCol];
      if (rook == null ||
          rook.type != 'r' ||
          rook.moved ||
          rook.white != p.white) {
        return false;
      }
      final start = fc + (right ? 1 : -1);
      final end = right ? 6 : 2;
      for (int c = start; right ? c <= end : c >= end; c += right ? 1 : -1) {
        if (board[row][c] != null) return false;
      }
      return true;
    }
    if (!canAttack(fr, fc, tr, tc)) return false;
    if (p.type == 'b' || p.type == 'r' || p.type == 'q') {
      return pathClear(fr, fc, tr, tc);
    }
    return true;
  }

  bool legalMove(int fr, int fc, int tr, int tc) {
    if (!pseudoLegal(fr, fc, tr, tc)) return false;
    final moving = board[fr][fc]!;
    final target = board[tr][tc];
    final oldEnPassantTarget = enPassantTarget;
    final enPassantCapture = moving.type == 'p' &&
        fc != tc &&
        target == null;
    final capturedPawn = enPassantCapture ? board[fr][tc] : null;
    final castling = moving.type == 'k' && (tc - fc).abs() == 2;
    final rookFrom = tc > fc ? 7 : 0;
    final rookTo = tc > fc ? 5 : 3;
    final rook = castling ? board[fr][rookFrom] : null;

    if (castling) {
      if (!kingSafe(moving.white)) return false;
      final transitCol = fc + (tc > fc ? 1 : -1);
      board[fr][fc] = null;
      board[fr][transitCol] = moving;
      final transitSafe = kingSafe(moving.white);
      board[fr][transitCol] = null;
      board[fr][fc] = moving;
      if (!transitSafe) return false;
    }

    board[tr][tc] = moving;
    board[fr][fc] = null;
    if (enPassantCapture) board[fr][tc] = null;
    if (castling) {
      board[fr][rookTo] = rook;
      board[fr][rookFrom] = null;
    }

    final safe = kingSafe(moving.white);

    board[fr][fc] = moving;
    board[tr][tc] = target;
    if (enPassantCapture) board[fr][tc] = capturedPawn;
    if (castling) {
      board[fr][rookFrom] = rook;
      board[fr][rookTo] = null;
    }
    enPassantTarget = oldEnPassantTarget;
    return safe;
  }

  bool kingSafe(bool forWhite) {
    int kr = -1, kc = -1;
    for (int r = 0; r < 8; r++) {
      for (int c = 0; c < 8; c++) {
        final p = board[r][c];
        if (p != null && p.type == 'k' && p.white == forWhite) {
          kr = r;
          kc = c;
        }
      }
    }
    if (kr < 0) return false;
    for (int r = 0; r < 8; r++) {
      for (int c = 0; c < 8; c++) {
        final p = board[r][c];
        if (p != null && p.white != forWhite) {
          if (p.type == 'p') {
            final dir = p.white ? -1 : 1;
            if (r + dir == kr && (c - kc).abs() == 1) return false;
          } else if (canAttack(r, c, kr, kc) &&
              (p.type == 'n' || p.type == 'k' ||
                  pathClear(r, c, kr, kc))) {
            return false;
          }
        }
      }
    }
    return true;
  }

  bool isCheckmateOrDraw() {
    for (int r = 0; r < 8; r++) {
      for (int c = 0; c < 8; c++) {
        final p = board[r][c];
        if (p != null && p.white == whiteTurn) {
          for (int tr = 0; tr < 8; tr++) {
            for (int tc = 0; tc < 8; tc++) {
              if (legalMove(r, c, tr, tc)) return false;
            }
          }
        }
      }
    }
    return true;
  }

  void onTap(int row, int col) {
    if (finished) return;
    if (selectedRow != null) {
      if (legalMove(selectedRow!, selectedCol!, row, col)) {
        makeMove(selectedRow!, selectedCol!, row, col);
        selectedRow = null;
        selectedCol = null;
        if (!finished && vsComputer && !whiteTurn) computerMove();
        return;
      }
    }
    final p = board[row][col];
    if (p != null && p.white == whiteTurn) {
      setState(() {
        selectedRow = row;
        selectedCol = col;
      });
    } else {
      setState(() {
        selectedRow = null;
        selectedCol = null;
      });
    }
  }

  void makeMove(int fr, int fc, int tr, int tc) {
    final p = board[fr][fc]!;
    if (!legalMove(fr, fc, tr, tc)) return;
    final wasPawnMove = p.type == 'p';
    final wasDoublePawnMove = wasPawnMove && (tr - fr).abs() == 2;
    final enPassantCapture = wasPawnMove &&
        fc != tc &&
        board[tr][tc] == null;
    if (enPassantCapture) board[fr][tc] = null;
    board[tr][tc] = p;
    board[fr][fc] = null;
    p.moved = true;

    if (p.type == 'k' && (tc - fc).abs() == 2) {
      final right = tc > fc;
      final rookFrom = right ? 7 : 0;
      final rookTo = right ? 5 : 3;
      board[tr][rookTo] = board[tr][rookFrom];
      board[tr][rookFrom] = null;
      board[tr][rookTo]?.moved = true;
    }
    if (p.type == 'p' && (tr == 0 || tr == 7)) {
      p.type = 'q';
    }
    enPassantTarget = wasDoublePawnMove
        ? [(fr + tr) ~/ 2, fc]
        : null;
    whiteTurn = !whiteTurn;
    setState(() {
      if (!kingSafe(whiteTurn)) {
        status = widget.arabic ? 'كش' : 'Check';
      } else {
        status = '';
      }
      if (isCheckmateOrDraw()) {
        finished = true;
        final checkmate = !kingSafe(whiteTurn);
        status = !kingSafe(whiteTurn)
            ? (widget.arabic ? 'كش مات' : 'Checkmate')
            : (widget.arabic ? 'تعادل' : 'Draw');
        PlayerProfile.recordResult(
          widget.prefs,
          checkmate ? !whiteTurn : null,
        );
      }
    });
  }

  void computerMove() {
    final moves = <List<int>>[];
    for (int r = 0; r < 8; r++) {
      for (int c = 0; c < 8; c++) {
        final p = board[r][c];
        if (p != null && p.white == whiteTurn) {
          for (int tr = 0; tr < 8; tr++) {
            for (int tc = 0; tc < 8; tc++) {
              if (legalMove(r, c, tr, tc)) moves.add([r, c, tr, tc]);
            }
          }
        }
      }
    }
    if (moves.isEmpty) return;
    moves.sort((a, b) {
      final av = board[a[2]][a[3]] == null
          ? 0
          : {'p': 1, 'n': 3, 'b': 3, 'r': 5, 'q': 9, 'k': 100}[board[a[2]][a[3]]!.type]!;
      final bv = board[b[2]][b[3]] == null
          ? 0
          : {'p': 1, 'n': 3, 'b': 3, 'r': 5, 'q': 9, 'k': 100}[board[b[2]][b[3]]!.type]!;
      return bv.compareTo(av);
    });
    final move = difficulty == 1
        ? moves[random.nextInt(moves.length)]
        : difficulty == 2
            ? moves[random.nextInt(min(5, moves.length))]
            : moves.first;
    Future.delayed(const Duration(milliseconds: 350), () {
      if (!mounted) return;
      makeMove(move[0], move[1], move[2], move[3]);
    });
  }

  String pieceGlyph(_ChessPiece p) {
    const white = {'k': '♔', 'q': '♕', 'r': '♖', 'b': '♗', 'n': '♘', 'p': '♙'};
    const black = {'k': '♚', 'q': '♛', 'r': '♜', 'b': '♝', 'n': '♞', 'p': '♟'};
    return p.white ? white[p.type]! : black[p.type]!;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('CHESS'),
        actions: [
          IconButton(onPressed: () => setState(reset), icon: const Icon(Icons.refresh)),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: SegmentedButton<bool>(
                segments: [
                  ButtonSegment(value: false, label: Text(widget.arabic ? 'محلي' : 'Local')),
                  ButtonSegment(value: true, label: Text(widget.arabic ? 'حاسوب' : 'Computer')),
                ],
                selected: {vsComputer},
                onSelectionChanged: (v) => setState(() {
                  vsComputer = v.first;
                  reset();
                }),
              ),
            ),
            if (vsComputer)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: SegmentedButton<int>(
                  segments: [
                    ButtonSegment(value: 1, label: Text(widget.arabic ? 'سهل' : 'Easy')),
                    ButtonSegment(value: 2, label: Text(widget.arabic ? 'متوسط' : 'Medium')),
                    ButtonSegment(value: 3, label: Text(widget.arabic ? 'صعب' : 'Hard')),
                  ],
                  selected: {difficulty},
                  onSelectionChanged: (values) =>
                      setState(() => difficulty = values.first),
                ),
              ),
            Expanded(
              child: AspectRatio(
                aspectRatio: 1,
                child: GridView.builder(
                  padding: const EdgeInsets.all(12),
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 8),
                  itemCount: 64,
                  itemBuilder: (_, index) {
                    final r = index ~/ 8;
                    final c = index % 8;
                    final p = board[r][c];
                    final selected = selectedRow == r && selectedCol == c;
                    return GestureDetector(
                      onTap: () => onTap(r, c),
                      child: Container(
                        decoration: BoxDecoration(
                          color: selected
                              ? const Color(0xFFD4AF37)
                              : ((r + c) % 2 == 0
                                  ? const Color(0xFFEDE0C4)
                                  : const Color(0xFF4A3D32)),
                          border: Border.all(color: Colors.black12),
                        ),
                        child: Center(
                          child: Text(
                            p == null ? '' : pieceGlyph(p),
                            style: TextStyle(
                              fontSize: 36,
                              color: p == null
                                  ? null
                                  : (p.white ? const Color(0xFFFDFDFD) : const Color(0xFF151515)),
                              shadows: p == null
                                  ? null
                                  : const [
                                      Shadow(
                                        offset: Offset(1, 1),
                                        blurRadius: 1,
                                        color: Colors.black54,
                                      )
                                    ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text(status.isEmpty
                  ? '${widget.arabic ? 'دور' : 'Turn'}: ${whiteTurn ? (widget.arabic ? 'الأبيض' : 'White') : (widget.arabic ? 'الأسود' : 'Black')}'
                  : status,
                  style: const TextStyle(
                      color: Color(0xFFD4AF37),
                      fontWeight: FontWeight.bold,
                      fontSize: 18)),
            ),
          ],
        ),
      ),
    );
  }
}

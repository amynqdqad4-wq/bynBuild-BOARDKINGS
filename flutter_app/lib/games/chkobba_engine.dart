class ChkobbaTurnEngine {
  static int nextTurn({
    required int currentTurn,
    required List<int> handCounts,
  }) {
    if (handCounts.every((count) => count == 0)) return -1;
    if (handCounts[currentTurn] > 0 && handCounts[1 - currentTurn] > 0) {
      return 1 - currentTurn;
    }
    return handCounts[currentTurn] > 0 ? currentTurn : 1 - currentTurn;
  }

  static bool shouldDealNewRound(List<int> handCounts, int deckCount) =>
      handCounts.every((count) => count == 0) && deckCount >= 6;

  static bool isRoundOver(List<int> handCounts, int deckCount) =>
      handCounts.every((count) => count == 0) && deckCount < 6;
}

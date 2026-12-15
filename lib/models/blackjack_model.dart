enum Suit {
  hearts,
  diamonds,
  clubs,
  spades
}

class Cards {
  String value;
  Suit suit;

  Cards({
    required this.value,
    required this.suit,
  });

  String get assetPath {
    return 'assets/data/cards/card${suit.name[0].toUpperCase()}${suit.name.substring(1)}$value.png';
  }
}

class BlackjackHand {
  final List<Cards> cards;
  bool isStanding;
  bool isBusted;

  BlackjackHand({
    List<Cards>? cards,
    this.isStanding = false,
    this.isBusted = false,
  }) : cards = cards ?? [];

  void addCard(Cards card) {
  cards.add(card);
}

  int get handValue {
    int total = 0;
    int aces = 0;
    for (final c in cards) {
      final v = _cardValue(c.value);
      total += v;
      if (v == 11) aces++;
    }
    while (total > 21 && aces > 0) {
      total -= 10;
      aces--;
    }
    return total;
  }

  bool get isBlackjack => cards.length == 2 && handValue == 21;


  int _cardValue(String v) {
    switch (v) {
      case 'A': return 11;
      case 'K': case 'Q': case 'J': return 10;
    default: return int.tryParse(v) ?? 0;
    }
  }

}

class BlackjackPlayer {
  String name;
  BlackjackHand hand;

  BlackjackPlayer({
    required this.name,
    BlackjackHand? hand,
  }) : hand = hand ?? BlackjackHand();
}

enum BlackjackPhase { waiting, playerTurn, dealerTurn, roundEnd }

class BlackjackState {
  BlackjackPlayer player;
  BlackjackPlayer dealer;
  List<Cards> deck;
  BlackjackPhase phase;

  BlackjackState({
    BlackjackPlayer? player,
    BlackjackPlayer? dealer,
    List<Cards>? deck,
    this.phase = BlackjackPhase.waiting,
  }) : player = player ?? BlackjackPlayer(name: 'Player'),
       dealer = dealer ?? BlackjackPlayer(name: 'Dealer'),
       deck = deck ?? [];
}

import 'dart:math';
import '../models/blackjack_model.dart';

class BlackjackPresenter {
  BlackjackState game = BlackjackState();

  String result = '';

  final Random random = Random();

  List<Cards> createDeck() {
    List<Cards> deck = [];

    List<String> values = [
      'A', '2', '3', '4', '5', '6', '7',
      '8', '9', '10', 'J', 'Q', 'K'
    ];

    for (Suit suit in Suit.values) {
      for (String value in values) {
        deck.add(Cards(value: value, suit: suit));
      }
    }

    return deck;
  }

  void startGame() {
    game = BlackjackState(deck: createDeck());

    game.deck.shuffle(random);

    result = '';

    for (int i = 0; i < 2; i++) {
      game.player.hand.addCard(game.deck.removeLast());
      game.dealer.hand.addCard(game.deck.removeLast());
    }

    if (game.player.hand.isBlackjack ||
        game.dealer.hand.isBlackjack) {
      if (game.player.hand.isBlackjack &&
          game.dealer.hand.isBlackjack) {
        result = 'Tie';
      } else if (game.player.hand.isBlackjack) {
        result = 'Blackjack';
      } else {
        result = 'Dealer Wins';
      }

      game.phase = BlackjackPhase.roundEnd;
    } else {
      game.phase = BlackjackPhase.playerTurn;
    }
  }

  void hit() {
    if (game.phase != BlackjackPhase.playerTurn) return;

    game.player.hand.addCard(game.deck.removeLast());

    if (game.player.hand.handValue > 21) {
      game.player.hand.isBusted = true;
      result = 'Dealer wins';
      game.phase = BlackjackPhase.roundEnd;
    }
  }

  void stand() {
    if (game.phase != BlackjackPhase.playerTurn) return;

    game.player.hand.isStanding = true;
    game.phase = BlackjackPhase.dealerTurn;

    while (game.dealer.hand.handValue < 17) {
      game.dealer.hand.addCard(game.deck.removeLast());
    }

    if (game.dealer.hand.handValue > 21) {
      game.dealer.hand.isBusted = true;
      result = 'You win';
    } else if (game.player.hand.handValue >
        game.dealer.hand.handValue) {
      result = 'You win';
    } else if (game.player.hand.handValue <
        game.dealer.hand.handValue) {
      result = 'Dealer wins';
    } else {
      result = 'Tie';
    }

    game.phase = BlackjackPhase.roundEnd;
  }

List<Cards> get playerCards {
  return game.player.hand.cards;
}

List<Cards> get dealerCards {
  return game.dealer.hand.cards;
}

int get playerScore {
  return game.player.hand.handValue;
}

int get dealerScore {
  return game.dealer.hand.handValue;
}

bool get isPlayerTurn {
  return game.phase == BlackjackPhase.playerTurn;
}

bool get isGameOver {
  return game.phase == BlackjackPhase.roundEnd;
}
}

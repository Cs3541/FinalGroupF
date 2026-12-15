import 'package:flutter/material.dart';
import '../presenters/blackjack_presenter.dart';

class BlackjackScreen extends StatefulWidget {
  const BlackjackScreen({super.key});

  @override
  State<BlackjackScreen> createState() => _BlackjackScreenState();
}

class _BlackjackScreenState extends State<BlackjackScreen> {
  final BlackjackPresenter presenter = BlackjackPresenter();

  @override
  void initState() {
    super.initState();
    presenter.startGame();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.green[800],
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'Dealer',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                    ),
                  ),

                  const SizedBox(height: 15),

                  Text(
                    'Score: ${presenter.dealerScore}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                    ),
                  ),

                  const SizedBox(height: 15),

                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 8,
                    children: presenter.dealerCards.map((card) {
                      return Image.asset(
                        card.assetPath,
                        width: 85,
                        height: 125,
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),

            Text(
              presenter.result,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
              ),
            ),

            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'player',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                    ),
                  ),

                  const SizedBox(height: 15),

                  Text(
                    'Score: ${presenter.playerScore}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                    ),
                  ),

                  const SizedBox(height: 15),

                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 8,
                    children: presenter.playerCards.map((card) {
                      return Image.asset(
                        card.assetPath,
                        width: 85,
                        height: 125,
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton(
                    onPressed: presenter.isPlayerTurn
                        ? () {
                            setState(() {
                              presenter.hit();
                            });
                          }
                        : null,
                    child: const Text('Hit'),
                  ),

                  ElevatedButton(
                    onPressed: presenter.isPlayerTurn
                        ? () {
                            setState(() {
                              presenter.stand();
                            });
                          }
                        : null,
                    child: const Text('Stand'),
                  ),

                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        presenter.startGame();
                      });
                    },
                    child: const Text('New Game'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

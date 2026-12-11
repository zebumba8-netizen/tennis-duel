import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tennis Duel',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0B6623),
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // Court size - we use 0.0 to 1.0 so it works on any phone
  double ballX = 0.5;
  double ballY = 0.5;
  double ballDX = 0.008;
  double ballDY = 0.012;

  double paddleTopX = 0.5;
  double paddleBottomX = 0.5;

  int scoreTop = 0;
  int scoreBottom = 0;
  String message = 'TAP START TO PLAY';
  bool isPlaying = false;
  Timer? timer;

  void startGame() {
    setState(() {
      scoreTop = 0;
      scoreBottom = 0;
      message = 'PLAYER 1 (BOTTOM) vs PLAYER 2 (TOP)';
      isPlaying = true;
      resetBall();
    });
    timer?.cancel();
    timer = Timer.periodic(const Duration(milliseconds: 16), (_) {
      updateGame();
    });
  }

  void resetBall() {
    ballX = 0.5;
    ballY = 0.5;
    final Random r = Random();
    ballDX = r.nextBool() ? 0.008 : -0.008;
    ballDY = r.nextBool() ? 0.012 : -0.012;
  }

  void updateGame() {
    if (!isPlaying) return;

    setState(() {
      ballX += ballDX;
      ballY += ballDY;

      // Bounce off left / right walls
      if (ballX <= 0.02 || ballX >= 0.98) {
        ballDX = -ballDX;
      }

      // Top paddle - Player 2
      if (ballY <= 0.12 && (ballX - paddleTopX).abs() < 0.12) {
        ballDY = ballDY.abs();
        ballDX += (Random().nextDouble() - 0.5) * 0.004;
      }

      // Bottom paddle - Player 1
      if (ballY >= 0.88 && (ballX - paddleBottomX).abs() < 0.12) {
        ballDY = -ballDY.abs();
        ballDX += (Random().nextDouble() - 0.5) * 0.004;
      }

      // Score - Ball passed top = Bottom scores
      if (ballY < 0.0) {
        scoreBottom++;
        checkWin();
        resetBall();
      }

      // Score - Ball passed bottom = Top scores
      if (ballY > 1.0) {
        scoreTop++;
        checkWin();
        resetBall();
      }
    });
  }

  void checkWin() {
    if (scoreTop >= 5) {
      message = '🏆 PLAYER 2 (TOP) WINS!';
      isPlaying = false;
      timer?.cancel();
    } else if (scoreBottom >= 5) {
      message = '🏆 PLAYER 1 (BOTTOM) WINS!';
      isPlaying = false;
      timer?.cancel();
    }
  }

  void movePaddle(bool isTop, double amount) {
    setState(() {
      if (isTop) {
        paddleTopX = (paddleTopX + amount).clamp(0.1, 0.9);
      } else {
        paddleBottomX = (paddleBottomX + amount).clamp(0.1, 0.9);
      }
    });
  }

  Widget buildControls(bool isTop, Color color, String label) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        ElevatedButton(
          onPressed: () => movePaddle(isTop, -0.08),
          style: ElevatedButton.styleFrom(
            backgroundColor: color,
            foregroundColor: Colors.black,
            minimumSize: const Size(80, 50),
          ),
          child: const Text('◀ LEFT', style: TextStyle(fontWeight: FontWeight.bold)),
        ),
        const SizedBox(width: 10),
        Text(label,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
        const SizedBox(width: 10),
        ElevatedButton(
          onPressed: () => movePaddle(isTop, 0.08),
          style: ElevatedButton.styleFrom(
            backgroundColor: color,
            foregroundColor: Colors.black,
            minimumSize: const Size(80, 50),
          ),
          child: const Text('RIGHT ▶', style: TextStyle(fontWeight: FontWeight.bold)),
        ),
      ],
    );
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('🎾 TENNIS DUEL - 2 PLAYER'),
        backgroundColor: const Color(0xFF0B6623),
        centerTitle: true,
      ),
      body: Column(
        children: <Widget>[
          // Score
          Container(
            padding: const EdgeInsets.all(10),
            color: Colors.black,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: <Widget>[
                Text('P2 TOP: $scoreTop',
                    style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.red)),
                Text('P1 BOTTOM: $scoreBottom',
                    style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.yellow)),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8),
            child: Text(message,
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.bold)),
          ),

          // Top Controls - Player 2
          buildControls(true, Colors.red, 'PLAYER 2'),

          const SizedBox(height: 5),

          // COURT
          Expanded(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(
                color: const Color(0xFF1E8A3A),
                border: Border.all(color: Colors.white, width: 3),
                borderRadius: BorderRadius.circular(10),
              ),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final double w = constraints.maxWidth;
                  final double h = constraints.maxHeight;
                  return Stack(
                    children: <Widget>[
                      // Middle net line
                      Positioned(
                        top: h * 0.5 - 1,
                        left: 0,
                        right: 0,
                        child: Container(height: 2, color: Colors.white),
                      ),
                      // Top paddle
                      Positioned(
                        top: h * 0.08,
                        left: paddleTopX * w - 40,
                        child: Container(
                          width: 80,
                          height: 14,
                          decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                      // Bottom paddle
                      Positioned(
                        top: h * 0.88,
                        left: paddleBottomX * w - 40,
                        child: Container(
                          width: 80,
                          height: 14,
                          decoration: BoxDecoration(
                            color: Colors.yellow,
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                      // Ball
                      Positioned(
                        top: ballY * h - 10,
                        left: ballX * w - 10,
                        child: Container(
                          width: 20,
                          height: 20,
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: const Center(
                            child: Text('🎾',
                                style: TextStyle(fontSize: 12)),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),

          const SizedBox(height: 10),

          // Bottom Controls - Player 1
          buildControls(false, Colors.yellow, 'PLAYER 1'),

          const SizedBox(height: 10),

          SizedBox(
            width: double.infinity,
            height: 55,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: ElevatedButton(
                onPressed: startGame,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.black,
                ),
                child: const Text('START / RESTART',
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ),
          ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }
}
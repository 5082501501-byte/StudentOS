import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TetrisGame extends StatefulWidget {
  const TetrisGame({super.key});

  @override
  State<TetrisGame> createState() => _TetrisGameState();
}

class _TetrisGameState extends State<TetrisGame> {
  static const int row = 20;
  static const int col = 12;
  List<List<int>> grid = List.generate(row, (i) => List.filled(col, 0));
  Timer? timer;
  
  int score = 0;
  int highScore = 0;
  int level = 1;
  int targetScore = 500; 

  final List<List<List<int>>> shapes = [
    [[0, -1], [0, 0], [0, 1], [0, 2]], // I
    [[0, 0], [1, 0], [0, 1], [1, 1]], // O
    [[-1, 0], [0, 0], [1, 0], [0, 1]], // T
    [[0, 0], [1, 0], [0, 1], [-1, 1]], // S
    [[0, 0], [-1, 0], [0, 1], [1, 1]], // Z
    [[0, -1], [0, 0], [0, 1], [1, 1]], // L
    [[0, -1], [0, 0], [0, 1], [-1, 1]], // J
  ];

  List<List<int>> currentPiece = [];
  int currentX = 5;
  int currentY = 0;

  @override
  void initState() {
    super.initState();
    _loadHighScore();
  }

  // --- PERSISTENCE METHODS ---
  // RESOLVED: Defined to prevent GE5CFE876 error
  Future<void> _loadHighScore() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() => highScore = prefs.getInt('tetris_high_score') ?? 0);
    }
  }

  Future<void> _saveHighScore() async {
    if (score > highScore) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('tetris_high_score', score);
      if (mounted) {
        setState(() => highScore = score);
      }
    }
  }

  // --- GAME LOGIC ---
  void startGame() {
    setState(() {
      grid = List.generate(row, (i) => List.filled(col, 0));
      score = 0;
      level = 1;
      targetScore = 500;
      _spawnPiece();
    });
    _startTimer();
  }

  void _startTimer() {
    timer?.cancel();
    int speed = (650 - (level * 50)).clamp(100, 600); 
    timer = Timer.periodic(Duration(milliseconds: speed), (t) => moveDown());
  }

  void _spawnPiece() {
    currentPiece = shapes[Random().nextInt(shapes.length)];
    currentX = 5;
    currentY = 0;
    if (!_canMove(currentX, currentY)) {
      timer?.cancel();
      _saveHighScore();
      _showGameOver(); // RESOLVED: Triggered on Kernel Failure
    }
  }

  void moveDown() {
    if (mounted) {
      setState(() {
        if (_canMove(currentX, currentY + 1)) {
          currentY++;
        } else {
          _landPiece();
        }
      });
    }
  }

  bool _canMove(int nx, int ny) {
    for (var pos in currentPiece) {
      int px = nx + pos[0];
      int py = ny + pos[1];
      if (px < 0 || px >= col || py >= row) return false;
      if (py >= 0 && grid[py][px] != 0) return false;
    }
    return true;
  }

  void _landPiece() {
    for (var pos in currentPiece) {
      if (currentY + pos[1] >= 0) {
        grid[currentY + pos[1]][currentX + pos[0]] = 1;
      }
    }
    _clearLines();
    _spawnPiece();
  }

  void _clearLines() {
    int linesCleared = 0;
    for (int i = 0; i < row; i++) {
      if (!grid[i].contains(0)) {
        grid.removeAt(i);
        grid.insert(0, List.filled(col, 0));
        linesCleared++;
      }
    }
    if (linesCleared > 0) {
      setState(() {
        score += (linesCleared * 100);
        if (score >= targetScore && level < 10) {
          level++;
          targetScore += (level * 500);
          _startTimer(); 
        }
      });
    }
  }

  // RESOLVED: Defined to fix build error
  void _showGameOver() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A2E),
        title: const Text("KERNEL PANIC", style: TextStyle(color: Colors.redAccent)),
        content: Text("Critical Failure.\nFinal Score: $score\nSystem Best: $highScore", 
          style: const TextStyle(color: Colors.white)),
        actions: [
          TextButton(
            onPressed: () { 
              Navigator.pop(ctx); 
              startGame(); 
            }, 
            child: const Text("REBOOT SYSTEM", style: TextStyle(color: Colors.cyanAccent))
          )
        ],
      ),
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
      backgroundColor: Colors.transparent,
      // FIX: SingleChildScrollView removed to resolve vertical overflow
      body: RawKeyboardListener(
        focusNode: FocusNode()..requestFocus(),
        onKey: (event) {
          if (event is RawKeyDownEvent) {
            if (event.logicalKey == LogicalKeyboardKey.arrowLeft && _canMove(currentX - 1, currentY)) {
              setState(() => currentX--);
            } else if (event.logicalKey == LogicalKeyboardKey.arrowRight && _canMove(currentX + 1, currentY)) {
              setState(() => currentX++);
            } else if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
              moveDown(); 
            }
          }
        },
        child: LayoutBuilder(
          builder: (context, constraints) {
            return Column(
              children: [
                const SizedBox(height: 5),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _statWidget("LEVEL", level.toString(), Colors.greenAccent),
                    _statWidget("SCORE", score.toString(), Colors.cyanAccent),
                    _statWidget("NEXT", targetScore.toString(), Colors.orangeAccent),
                  ],
                ),
                const SizedBox(height: 5),
                Expanded( // Added Expanded to dynamically fit the game board
                  child: Center(
                    child: AspectRatio(
                      aspectRatio: col / row,
                      child: Container(
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.cyanAccent, width: 2),
                          color: Colors.black.withOpacity(0.8),
                        ),
                        child: GridView.builder(
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: col),
                          itemCount: row * col,
                          itemBuilder: (context, index) {
                            int x = index % col;
                            int y = index ~/ col;
                            bool isPart = false;
                            for (var pos in currentPiece) {
                              if (currentX + pos[0] == x && currentY + pos[1] == y) isPart = true;
                            }
                            return Container(
                              margin: const EdgeInsets.all(0.5),
                              decoration: BoxDecoration(
                                color: grid[y][x] != 0 ? Colors.blueGrey : (isPart ? Colors.cyanAccent : Colors.transparent),
                                borderRadius: BorderRadius.circular(2),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                ElevatedButton.icon(
                  onPressed: startGame,
                  icon: const Icon(Icons.play_arrow),
                  label: const Text("INITIALIZE SUBSYSTEM"),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.blueGrey[900]),
                ),
                const SizedBox(height: 10),
              ],
            );
          }
        ),
      ),
    );
  }

  Widget _statWidget(String label, String value, Color color) {
    return Column(
      children: [
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 10)),
        Text(value, style: TextStyle(color: color, fontSize: 18, fontWeight: FontWeight.bold)),
      ],
    );
  }
}
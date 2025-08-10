
// lib/main.dart
// Simplified Flutter prototype scaffold for Trivia World (30 regions)
// This prototype uses a placeholder SVG and grid-based tappable areas.
// It supports Web + Android testing via flutter run.

import 'package:flutter/material.dart';
import 'dart:async';
import 'models/region.dart';

void main() {
  runApp(TriviaWorldApp());
}

class TriviaWorldApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Trivia World Prototype',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: MapScreen(),
    );
  }
}

class MapScreen extends StatefulWidget {
  @override
  _MapScreenState createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  late List<Region> regions;
  Map<String, Color> teamColors = {
    'team_red': Colors.red,
    'team_blue': Colors.blue,
    'team_green': Colors.green,
    'team_yellow': Colors.orange,
    '': Colors.grey.shade300,
  };

  List<Map<String, double>> regionBoxes = [];

  String currentTeam = 'team_red';
  int timeLeft = 30;
  Timer? questionTimer;
  String currentQuestion = '';
  String currentDifficulty = 'easy';

  @override
  void initState() {
    super.initState();
    regions = List.generate(30, (i) => Region(id: i + 1, name: 'Region ${i + 1}'));
    _initRegionBoxes();
  }

  void _initRegionBoxes() {
    int cols = 6;
    int rows = 5;
    for (int r = 0; r < rows; r++) {
      for (int c = 0; c < cols; c++) {
        double left = c / cols;
        double top = r / rows;
        double width = 1 / cols;
        double height = 1 / rows;
        regionBoxes.add({'left': left, 'top': top, 'w': width, 'h': height});
      }
    }
  }

  void startQuestion(String difficulty) {
    setState(() {
      currentDifficulty = difficulty;
      if (difficulty == 'easy') timeLeft = 30;
      else if (difficulty == 'medium') timeLeft = 45;
      else timeLeft = 60;
      currentQuestion = 'Sample: What is the capital of Region X?';
    });
    questionTimer?.cancel();
    questionTimer = Timer.periodic(Duration(seconds: 1), (t) {
      setState(() {
        timeLeft -= 1;
        if (timeLeft <= 0) {
          t.cancel();
          _onTimeExpired();
        }
      });
    });
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => QuestionDialog(
        question: currentQuestion,
        onAnswer: (correct) {
          questionTimer?.cancel();
          if (correct) _onCorrectAnswer();
          Navigator.of(context).pop();
        },
      ),
    );
  }

  void _onTimeExpired() {
    if (Navigator.canPop(context)) Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Time expired')));
  }

  void _onCorrectAnswer() {
    setState(() {
      Region? pick = regions.firstWhere((r) => r.ownerId == '', orElse: () => regions[0]);
      pick.ownerId = currentTeam;
    });
  }

  void toggleOwner(int regionIndex) {
    setState(() {
      if (regions[regionIndex].ownerId == currentTeam) regions[regionIndex].ownerId = '';
      else regions[regionIndex].ownerId = currentTeam;
    });
  }

  @override
  void dispose() {
    questionTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Trivia World (Prototype)'),
        actions: [
          PopupMenuButton<String>(
            onSelected: (v) => setState(() => currentTeam = v),
            itemBuilder: (_) => [
              PopupMenuItem(value: 'team_red', child: Text('Play as Red')),
              PopupMenuItem(value: 'team_blue', child: Text('Play as Blue')),
              PopupMenuItem(value: 'team_green', child: Text('Play as Green')),
              PopupMenuItem(value: 'team_yellow', child: Text('Play as Yellow')),
            ],
          )
        ],
      ),
      body: Column(
        children: [
          Expanded(
            flex: 6,
            child: LayoutBuilder(builder: (context, constraints) {
              return Stack(
                children: [
                  Positioned.fill(
                    child: Container(
                      color: Colors.blueGrey[50],
                      child: Center(child: Text('Map Placeholder - assets/world_30_regions.svg')),
                    ),
                  ),
                  for (int i = 0; i < regionBoxes.length; i++)
                    Positioned(
                      left: regionBoxes[i]['left']! * constraints.maxWidth,
                      top: regionBoxes[i]['top']! * constraints.maxHeight,
                      width: regionBoxes[i]['w']! * constraints.maxWidth,
                      height: regionBoxes[i]['h']! * constraints.maxHeight,
                      child: GestureDetector(
                        onTap: () {
                          toggleOwner(i);
                          startQuestion('easy');
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            color: regions[i].ownerId == '' ? Colors.transparent : teamColors[regions[i].ownerId]!.withOpacity(0.35),
                            border: Border.all(color: Colors.black12),
                          ),
                          child: Align(
                            alignment: Alignment.topLeft,
                            child: Padding(
                              padding: EdgeInsets.all(4.0),
                              child: Text('R${i + 1}', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              );
            }),
          ),
          Expanded(
            flex: 2,
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      ElevatedButton(
                        onPressed: () => startQuestion('easy'),
                        child: Text('Ask Easy (30s)'),
                      ),
                      ElevatedButton(
                        onPressed: () => startQuestion('medium'),
                        child: Text('Ask Medium (45s)'),
                      ),
                      ElevatedButton(
                        onPressed: () => startQuestion('hard'),
                        child: Text('Ask Hard (60s)'),
                      ),
                    ],
                  ),
                  SizedBox(height: 8),
                  Row(
                    children: [
                      Text('Current team: '),
                      Container(width: 12, height: 12, color: teamColors[currentTeam]),
                      SizedBox(width: 8),
                      Text(currentTeam),
                      Spacer(),
                      ElevatedButton(onPressed: () => _showRegionsList(), child: Text('Regions'))
                    ],
                  ),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }

  void _showRegionsList() {
    showModalBottomSheet(
      context: context,
      builder: (_) => Container(
        height: 400,
        child: ListView.builder(
          itemCount: regions.length,
          itemBuilder: (_, i) {
            return ListTile(
              title: Text('${regions[i].name}'),
              subtitle: Text('Owner: ${regions[i].ownerId == '' ? 'None' : regions[i].ownerId}'),
              trailing: regions[i].ownerId != '' ? Container(width: 16, height: 16, color: teamColors[regions[i].ownerId]) : null,
              onTap: () => Navigator.of(context).pop(),
            );
          },
        ),
      ),
    );
  }
}

class QuestionDialog extends StatefulWidget {
  final String question;
  final void Function(bool correct) onAnswer;
  QuestionDialog({required this.question, required this.onAnswer});
  @override
  _QuestionDialogState createState() => _QuestionDialogState();
}

class _QuestionDialogState extends State<QuestionDialog> {
  int selected = -1;
  List<String> options = ['A', 'B', 'C', 'D'];

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Question'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(widget.question),
          SizedBox(height: 12),
          for (int i = 0; i < 4; i++)
            ListTile(
              title: Text('Option ${options[i]}'),
              leading: Radio<int>(value: i, groupValue: selected, onChanged: (v) => setState(() => selected = v!)),
            )
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => widget.onAnswer(false),
          child: Text('Wrong'),
        ),
        ElevatedButton(
          onPressed: selected >= 0 ? () => widget.onAnswer(true) : null,
          child: Text('Submit'),
        )
      ],
    );
  }
}

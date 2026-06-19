import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/audio_provider.dart';

class SinglePlayerQuizScreen extends StatefulWidget {
  final String quizTitle;
  final Color themeColor;
  final List<Map<String, dynamic>> questions;

  const SinglePlayerQuizScreen({
    super.key,
    required this.quizTitle,
    required this.themeColor,
    required this.questions,
  });

  @override
  State<SinglePlayerQuizScreen> createState() => _SinglePlayerQuizScreenState();
}

class _SinglePlayerQuizScreenState extends State<SinglePlayerQuizScreen> {
  int _currentIndex = 0;
  int _score = 0;
  int _secondsLeft = 15;
  Timer? _timer;
  final Stopwatch _stopwatch = Stopwatch();
  final List<String?> _userAnswers = [];
  bool _isFinished = false;
  String? _selectedOptionTemp; // Tracks selected option for animation delay
  late AudioProvider _audioProvider;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _audioProvider = Provider.of<AudioProvider>(context, listen: false);
      _audioProvider.playGameMusic();
    });
    _startQuiz();
  }

  void _startQuiz() {
    _currentIndex = 0;
    _score = 0;
    _userAnswers.clear();
    _isFinished = false;
    _selectedOptionTemp = null;
    _stopwatch.reset();
    _stopwatch.start();
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _secondsLeft = 15;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        if (_secondsLeft > 1) {
          _secondsLeft--;
        } else {
          _secondsLeft = 0;
          _timer?.cancel();
          _nextQuestion(null); // Time out
        }
      });
    });
  }

  void _nextQuestion(String? selectedOption) {
    _timer?.cancel();
    _userAnswers.add(selectedOption);

    // Check if correct
    final correctAns = widget.questions[_currentIndex]['jawaban_benar'] as String;
    if (selectedOption != null && selectedOption.toUpperCase() == correctAns.toUpperCase()) {
      final questionPoints = widget.questions[_currentIndex]['poin'] as int? ?? 10;
      _score += questionPoints;
    }

    if (_currentIndex < widget.questions.length - 1) {
      setState(() {
        _currentIndex++;
        _selectedOptionTemp = null;
      });
      _startTimer();
    } else {
      _stopwatch.stop();
      setState(() {
        _isFinished = true;
      });
    }
  }

  void _handleOptionSelect(String option) {
    if (_selectedOptionTemp != null) return; // Prevent double tap

    setState(() {
      _selectedOptionTemp = option;
    });

    // Short delay for user feedback animation before moving to the next question
    Future.delayed(const Duration(milliseconds: 350), () {
      if (mounted) {
        _nextQuestion(option);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _stopwatch.stop();
    _audioProvider.playMainMenuMusic();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final audioProvider = Provider.of<AudioProvider>(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.quizTitle),
        backgroundColor: widget.themeColor,
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            _showExitConfirmation();
          },
        ),
        actions: [
          IconButton(
            icon: Icon(audioProvider.isMuted ? Icons.volume_off : Icons.volume_up),
            onPressed: () => audioProvider.toggleMute(),
          ),
        ],
      ),
      body: _isFinished ? _buildResultsView() : _buildGameplayView(),
    );
  }

  void _showExitConfirmation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Keluar dari Kuis?'),
        content: const Text('Progres kuis Anda saat ini akan hilang.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              Navigator.pop(context); // Pop dialog
              Navigator.pop(context); // Pop screen
            },
            child: const Text('Keluar', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget _buildGameplayView() {
    final currentQuestion = widget.questions[_currentIndex];
    final progress = (_currentIndex + 1) / widget.questions.length;
    final timePercent = _secondsLeft / 15.0;

    return Container(
      color: Colors.grey.shade50,
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header / Progress
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Soal ${_currentIndex + 1} dari ${widget.questions.length}',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              Row(
                children: [
                  Icon(Icons.timer_outlined, color: _secondsLeft <= 5 ? Colors.red : widget.themeColor),
                  const SizedBox(width: 4),
                  Text(
                    '${_secondsLeft}s',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: _secondsLeft <= 5 ? Colors.red : Colors.black87,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: Colors.grey.shade200,
              valueColor: AlwaysStoppedAnimation<Color>(widget.themeColor),
              minHeight: 8,
            ),
          ),
          const SizedBox(height: 12),
          // Timer bar animation
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: timePercent,
              backgroundColor: Colors.grey.shade200,
              valueColor: AlwaysStoppedAnimation<Color>(
                _secondsLeft <= 5 ? Colors.red : Colors.orange.shade600,
              ),
              minHeight: 4,
            ),
          ),
          const SizedBox(height: 24),

          // Question Card
          Expanded(
            child: Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              elevation: 3,
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Center(
                  child: SingleChildScrollView(
                    child: Text(
                      currentQuestion['pertanyaan'] ?? '',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        height: 1.4,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Choices list
          Column(
            children: [
              _buildChoiceButton('A', currentQuestion['pilihan_a'] ?? ''),
              const SizedBox(height: 12),
              _buildChoiceButton('B', currentQuestion['pilihan_b'] ?? ''),
              const SizedBox(height: 12),
              _buildChoiceButton('C', currentQuestion['pilihan_c'] ?? ''),
              const SizedBox(height: 12),
              _buildChoiceButton('D', currentQuestion['pilihan_d'] ?? ''),
            ],
          ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }

  Widget _buildChoiceButton(String letter, String text) {
    final isSelected = _selectedOptionTemp == letter;

    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          backgroundColor: isSelected ? widget.themeColor : Colors.white,
          foregroundColor: isSelected ? Colors.white : Colors.black87,
          side: BorderSide(
            color: isSelected ? widget.themeColor : Colors.grey.shade300,
            width: 2,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        onPressed: () => _handleOptionSelect(letter),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: isSelected ? Colors.white.withOpacity(0.2) : Colors.grey.shade100,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                letter,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: isSelected ? Colors.white : Colors.black87,
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                text,
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultsView() {
    final maxPossibleScore = widget.questions.fold<int>(0, (sum, q) => sum + (q['poin'] as int? ?? 10));
    final durationSeconds = _stopwatch.elapsedMilliseconds / 1000.0;
    int correctCount = 0;
    for (int i = 0; i < widget.questions.length; i++) {
      final userAns = _userAnswers[i];
      final correctAns = widget.questions[i]['jawaban_benar'] as String;
      if (userAns != null && userAns.toUpperCase() == correctAns.toUpperCase()) {
        correctCount++;
      }
    }

    return Container(
      color: Colors.grey.shade50,
      child: ListView(
        padding: const EdgeInsets.all(20.0),
        children: [
          // Results Card
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
            elevation: 4,
            child: Container(
              padding: const EdgeInsets.all(24.0),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: LinearGradient(
                  colors: [widget.themeColor, widget.themeColor.withBlue(180)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                children: [
                  const Icon(Icons.emoji_events_rounded, color: Colors.white, size: 70),
                  const SizedBox(height: 12),
                  const Text(
                    'Kuis Selesai!',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Column(
                        children: [
                          const Text('SKOR', style: TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w500)),
                          const SizedBox(height: 6),
                          Text(
                            '$_score',
                            style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold),
                          ),
                          Text('dari $maxPossibleScore Poin', style: const TextStyle(color: Colors.white70, fontSize: 11)),
                        ],
                      ),
                      Container(height: 40, width: 1, color: Colors.white30),
                      Column(
                        children: [
                          const Text('AKURASI', style: TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w500)),
                          const SizedBox(height: 6),
                          Text(
                            '$correctCount / ${widget.questions.length}',
                            style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold),
                          ),
                          const Text('Benar', style: TextStyle(color: Colors.white70, fontSize: 11)),
                        ],
                      ),
                      Container(height: 40, width: 1, color: Colors.white30),
                      Column(
                        children: [
                          const Text('DURASI', style: TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w500)),
                          const SizedBox(height: 6),
                          Text(
                            '${durationSeconds.toStringAsFixed(1)}s',
                            style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold),
                          ),
                          const Text('Total Waktu', style: TextStyle(color: Colors.white70, fontSize: 11)),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Restart & Done Buttons
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _startQuiz,
                  icon: Icon(Icons.replay, color: widget.themeColor),
                  label: Text('Main Lagi', style: TextStyle(color: widget.themeColor, fontWeight: FontWeight.bold)),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    side: BorderSide(color: widget.themeColor, width: 2),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.home, color: Colors.white),
                  label: const Text('Kembali', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green.shade600,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 32),

          // Review Section Title
          const Text(
            'Tinjauan Jawaban',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),

          // Question List Review
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: widget.questions.length,
            itemBuilder: (context, qIdx) {
              final q = widget.questions[qIdx];
              final userAns = _userAnswers[qIdx];
              final correctAns = q['jawaban_benar'] as String;
              final isCorrect = userAns != null && userAns.toUpperCase() == correctAns.toUpperCase();

              return Card(
                margin: const EdgeInsets.only(bottom: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              '${qIdx + 1}. ${q['pertanyaan']}',
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, height: 1.3),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Icon(
                            isCorrect ? Icons.check_circle : Icons.cancel,
                            color: isCorrect ? Colors.green : Colors.red,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _buildReviewBadge('A', q['pilihan_a'] ?? '', userAns, correctAns),
                      const SizedBox(height: 6),
                      _buildReviewBadge('B', q['pilihan_b'] ?? '', userAns, correctAns),
                      const SizedBox(height: 6),
                      _buildReviewBadge('C', q['pilihan_c'] ?? '', userAns, correctAns),
                      const SizedBox(height: 6),
                      _buildReviewBadge('D', q['pilihan_d'] ?? '', userAns, correctAns),
                      const SizedBox(height: 10),
                      if (userAns == null)
                        Text(
                          'Waktu habis! Jawaban yang benar adalah $correctAns.',
                          style: TextStyle(color: Colors.red.shade700, fontWeight: FontWeight.bold, fontSize: 13),
                        )
                      else if (!isCorrect)
                        Text(
                          'Salah! Jawaban yang benar adalah $correctAns.',
                          style: TextStyle(color: Colors.red.shade700, fontWeight: FontWeight.bold, fontSize: 13),
                        )
                      else
                        Text(
                          'Benar! Jawaban Anda tepat.',
                          style: TextStyle(color: Colors.green.shade700, fontWeight: FontWeight.bold, fontSize: 13),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildReviewBadge(String letter, String text, String? userAns, String correctAns) {
    final isUserSelected = userAns?.toUpperCase() == letter.toUpperCase();
    final isCorrectAns = correctAns.toUpperCase() == letter.toUpperCase();

    Color bgColor = Colors.white;
    Color borderCol = Colors.grey.shade300;
    Color textCol = Colors.black87;

    if (isCorrectAns) {
      bgColor = Colors.green.shade50;
      borderCol = Colors.green.shade400;
      textCol = Colors.green.shade900;
    } else if (isUserSelected && !isCorrectAns) {
      bgColor = Colors.red.shade50;
      borderCol = Colors.red.shade400;
      textCol = Colors.red.shade900;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: borderCol, width: 1.5),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: isCorrectAns
                  ? Colors.green.shade200
                  : (isUserSelected ? Colors.red.shade200 : Colors.grey.shade100),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              letter,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: isCorrectAns
                    ? Colors.green.shade900
                    : (isUserSelected ? Colors.red.shade900 : Colors.black87),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: textCol,
                fontWeight: (isCorrectAns || isUserSelected) ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
          if (isCorrectAns)
            const Icon(Icons.check, color: Colors.green, size: 18)
          else if (isUserSelected)
            const Icon(Icons.close, color: Colors.red, size: 18),
        ],
      ),
    );
  }
}

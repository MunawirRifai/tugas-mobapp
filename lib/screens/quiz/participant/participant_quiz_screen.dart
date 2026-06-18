import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/quiz_provider.dart';
import '../../../providers/audio_provider.dart';
import 'participant_leaderboard_screen.dart';

class ParticipantQuizScreen extends StatefulWidget {
  const ParticipantQuizScreen({super.key});

  @override
  State<ParticipantQuizScreen> createState() => _ParticipantQuizScreenState();
}

class _ParticipantQuizScreenState extends State<ParticipantQuizScreen> with SingleTickerProviderStateMixin {
  late AnimationController _pulsationController;
  late Animation<double> _pulseAnimation;
  bool _isBuzzing = false;
  late AudioProvider _audioProvider;

  @override
  void initState() {
    super.initState();
    _pulsationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.15).animate(
      CurvedAnimation(parent: _pulsationController, curve: Curves.easeInOut),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _audioProvider = Provider.of<AudioProvider>(context, listen: false);
      _audioProvider.playGameMusic();
    });
  }

  @override
  void dispose() {
    _audioProvider.stopMusic();
    _pulsationController.dispose();
    super.dispose();
  }

  Future<void> _handleBuzzerPress(QuizProvider provider) async {
    if (_isBuzzing) return;
    setState(() {
      _isBuzzing = true;
    });

    final success = await provider.pressBuzzer();
    if (mounted) {
      setState(() {
        _isBuzzing = false;
      });
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Anda memenangkan buzzer! Silahkan menjawab!'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Buzzer gagal! Peserta lain lebih cepat.'),
            backgroundColor: Colors.orange,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<QuizProvider>(context);
    final audioProvider = Provider.of<AudioProvider>(context);
    final room = provider.currentRoom;
    final question = provider.currentQuestion;

    if (room == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Kuis')),
        body: const Center(child: Text('Koneksi room terputus')),
      );
    }

    // Auto navigate when quiz completes
    if (room.status == 'finished') {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const ParticipantLeaderboardScreen()),
        );
      });
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (question == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Menunggu Soal'),
          backgroundColor: Colors.teal,
          foregroundColor: Colors.white,
          automaticallyImplyLeading: false,
          actions: [
            IconButton(
              icon: Icon(audioProvider.isMuted ? Icons.volume_off : Icons.volume_up, color: Colors.white),
              onPressed: () => audioProvider.toggleMute(),
            ),
          ],
        ),
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.teal, Colors.indigo],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                CircularProgressIndicator(color: Colors.white),
                SizedBox(height: 20),
                Text(
                  'Menunggu Host memulai kuis / soal berikutnya...',
                  style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      );
    }

    final String userId = provider.currentUserId ?? '';
    final bool isBuzzerWinner = room.buzzerWinnerId == userId;
    final bool buzzerHasWinner = room.buzzerWinnerId != null;

    return Scaffold(
      appBar: AppBar(
        title: Text('Soal ${room.currentQuestionIndex + 1}'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: Icon(audioProvider.isMuted ? Icons.volume_off : Icons.volume_up, color: Colors.white),
            onPressed: () => audioProvider.toggleMute(),
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.teal, Colors.indigo],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 1. Question Card
                Card(
                  elevation: 5,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Pertanyaan:',
                          style: TextStyle(color: Colors.grey.shade600, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          question.pertanyaan,
                          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // 2. Main Action Area depending on buzzer state
                Expanded(
                  child: _buildMainPlayArea(context, provider, room, question, isBuzzerWinner, buzzerHasWinner),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMainPlayArea(
    BuildContext context,
    QuizProvider provider,
    dynamic room,
    dynamic question,
    bool isBuzzerWinner,
    bool buzzerHasWinner,
  ) {
    // Stage 1: No winner yet -> Buzzer is open
    if (!buzzerHasWinner) {
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            'BERSIAPLAH!',
            style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800, letterSpacing: 2),
          ),
          const SizedBox(height: 8),
          const Text(
            'Tekan buzzer secepat mungkin untuk menjawab!',
            style: TextStyle(color: Colors.white70, fontSize: 14),
            textAlign: TextAlign.center,
          ),
          const Spacer(),
          // Pulsing Buzzer Button
          ScaleTransition(
            scale: _pulseAnimation,
            child: InkWell(
              onTap: _isBuzzing ? null : () => _handleBuzzerPress(provider),
              customBorder: const CircleBorder(),
              child: Container(
                width: 180,
                height: 180,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.redAccent.shade400,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.red.withOpacity(0.5),
                      blurRadius: 25,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: _isBuzzing
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        'BUZZER',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.5,
                        ),
                      ),
              ),
            ),
          ),
          const Spacer(),
        ],
      );
    }

    // Stage 2: Winner is selected
    // Case A: You are the winner
    if (isBuzzerWinner) {
      if (!room.answerSubmitted) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.greenAccent.shade700,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                'BUZZER ANDA TERCEPAT! SILAKAN PILIH JAWABAN:',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildOptionButton(provider, 'A', question.pilihanA),
                  _buildOptionButton(provider, 'B', question.pilihanB),
                  _buildOptionButton(provider, 'C', question.pilihanC),
                  _buildOptionButton(provider, 'D', question.pilihanD),
                ],
              ),
            ),
          ],
        );
      } else {
        // You submitted answer, show outcome
        final isCorrect = room.answerCorrect == true;

        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isCorrect ? Icons.check_circle_outline : Icons.cancel_outlined,
              size: 100,
              color: isCorrect ? Colors.greenAccent : Colors.redAccent,
            ),
            const SizedBox(height: 16),
            Text(
              isCorrect ? 'JAWABAN ANDA BENAR!' : 'JAWABAN ANDA SALAH!',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: isCorrect ? Colors.greenAccent : Colors.redAccent,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              isCorrect ? '+${question.poin} Poin ditambahkan!' : 'Menunggu tindakan Host...',
              style: const TextStyle(color: Colors.white70, fontSize: 16),
            ),
          ],
        );
      }
    }

    // Case B: Someone else is the winner
    final winnerName = room.buzzerWinnerName ?? 'Peserta';

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.lock_rounded, size: 70, color: Colors.amber),
        const SizedBox(height: 16),
        Text(
          'BUZZER TERKUNCI',
          style: TextStyle(color: Colors.amber.shade400, fontSize: 22, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(
          '$winnerName menekan buzzer lebih cepat!',
          style: const TextStyle(color: Colors.white, fontSize: 16),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),
        if (!room.answerSubmitted) ...[
          const CircularProgressIndicator(color: Colors.white70),
          const SizedBox(height: 16),
          Text(
            'Menunggu $winnerName menjawab...',
            style: const TextStyle(color: Colors.white70),
          ),
        ] else ...[
          // They answered!
          Icon(
            room.answerCorrect == true ? Icons.check : Icons.close,
            size: 60,
            color: room.answerCorrect == true ? Colors.greenAccent : Colors.redAccent,
          ),
          const SizedBox(height: 12),
          Text(
            room.answerCorrect == true
                ? 'Jawaban $winnerName BENAR!'
                : 'Jawaban $winnerName SALAH!',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: room.answerCorrect == true ? Colors.greenAccent : Colors.redAccent,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Harap tunggu instruksi Host selanjutnya.',
            style: TextStyle(color: Colors.white70),
          ),
        ],
      ],
    );
  }

  Widget _buildOptionButton(QuizProvider provider, String option, String text) {
    return SizedBox(
      width: double.infinity,
      height: 70,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: Colors.indigo,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          elevation: 3,
        ),
        onPressed: () => provider.submitAnswer(option),
        child: Row(
          children: [
            CircleAvatar(
              radius: 16,
              backgroundColor: Colors.indigo.shade700,
              child: Text(
                option,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                text,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.indigo),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

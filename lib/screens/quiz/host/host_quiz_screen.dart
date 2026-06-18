import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/quiz_provider.dart';
import '../../../providers/audio_provider.dart';
import 'host_leaderboard_screen.dart';

class HostQuizScreen extends StatefulWidget {
  const HostQuizScreen({super.key});

  @override
  State<HostQuizScreen> createState() => _HostQuizScreenState();
}

class _HostQuizScreenState extends State<HostQuizScreen> {
  late AudioProvider _audioProvider;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _audioProvider = Provider.of<AudioProvider>(context, listen: false);
      _audioProvider.playGameMusic();
    });
  }

  @override
  void dispose() {
    _audioProvider.stopMusic();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<QuizProvider>(context);
    final audioProvider = Provider.of<AudioProvider>(context);
    final room = provider.currentRoom;
    final question = provider.currentQuestion;

    if (room == null || question == null) {
      // If room is finished, navigate to leaderboard
      if (room?.status == 'finished') {
        Future.microtask(() {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const HostLeaderboardScreen()),
          );
        });
      }
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final isLastQuestion = room.currentQuestionIndex >= provider.questions.length - 1;

    return Scaffold(
      appBar: AppBar(
        title: Text('Soal ${room.currentQuestionIndex + 1} dari ${provider.questions.length}'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: Icon(audioProvider.isMuted ? Icons.volume_off : Icons.volume_up, color: Colors.white),
            onPressed: () => audioProvider.toggleMute(),
          ),
          IconButton(
            icon: const Icon(Icons.exit_to_app, color: Colors.white),
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Keluar Kuis?'),
                  content: const Text('Kuis akan dihentikan untuk seluruh peserta.'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Batal'),
                    ),
                    ElevatedButton(
                      onPressed: () {
                        provider.finishQuiz();
                        provider.leaveRoom();
                        Navigator.pop(context);
                        Navigator.pop(context);
                      },
                      child: const Text('Keluar'),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.indigo, Colors.deepPurple],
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
                // Question Card
                Card(
                  elevation: 5,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Pertanyaan:',
                              style: TextStyle(color: Colors.grey.shade600, fontWeight: FontWeight.bold),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.amber.shade100,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                '${question.poin} Poin',
                                style: TextStyle(color: Colors.amber.shade900, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          question.pertanyaan,
                          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 20),
                        // Choices Display
                        _buildChoiceRow('A', question.pilihanA, question.jawabanBenar == 'A'),
                        _buildChoiceRow('B', question.pilihanB, question.jawabanBenar == 'B'),
                        _buildChoiceRow('C', question.pilihanC, question.jawabanBenar == 'C'),
                        _buildChoiceRow('D', question.pilihanD, question.jawabanBenar == 'D'),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Buzzer Status Area
                Expanded(
                  child: Card(
                    color: Colors.white.withOpacity(0.1),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        children: [
                          const Text(
                            'STATUS BUZZER',
                            style: TextStyle(color: Colors.white70, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 12),
                          Expanded(
                            child: _buildBuzzerStatusContent(context, provider, room),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Control Bar
                Row(
                  children: [
                    if (room.buzzerWinnerId != null) ...[
                      Expanded(
                        child: ElevatedButton.icon(
                          icon: const Icon(Icons.refresh),
                          label: const Text('Reset Buzzer'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.amber.shade800,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          onPressed: () => provider.unlockBuzzer(),
                        ),
                      ),
                      const SizedBox(width: 12),
                    ],
                    Expanded(
                      flex: 2,
                      child: ElevatedButton.icon(
                        icon: Icon(isLastQuestion ? Icons.leaderboard : Icons.arrow_forward),
                        label: Text(
                          isLastQuestion ? 'LIHAT LEADERBOARD' : 'SOAL BERIKUTNYA',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () async {
                          if (isLastQuestion) {
                            await provider.finishQuiz();
                            if (context.mounted) {
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(builder: (context) => const HostLeaderboardScreen()),
                              );
                            }
                          } else {
                            await provider.nextQuestion();
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildChoiceRow(String label, String text, bool isCorrect) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isCorrect ? Colors.green.shade50 : Colors.grey.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isCorrect ? Colors.green : Colors.grey.shade300,
          width: isCorrect ? 2 : 1,
        ),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 12,
            backgroundColor: isCorrect ? Colors.green : Colors.grey,
            child: Text(
              label,
              style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontWeight: isCorrect ? FontWeight.bold : FontWeight.normal,
                color: isCorrect ? Colors.green.shade900 : Colors.black87,
              ),
            ),
          ),
          if (isCorrect) const Icon(Icons.check_circle, color: Colors.green, size: 20),
        ],
      ),
    );
  }

  Widget _buildBuzzerStatusContent(BuildContext context, QuizProvider provider, dynamic room) {
    // 1. Waiting for buzz
    if (room.buzzerWinnerId == null) {
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.wifi_tethering_rounded, size: 60, color: Colors.amber),
          const SizedBox(height: 12),
          const Text(
            'Menunggu Peserta Memencet Buzzer...',
            style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          // Show buzzer logs order (if any)
          if (provider.buzzerLogs.isNotEmpty) ...[
            const Text(
              'Urutan Menekan:',
              style: TextStyle(color: Colors.white70, fontSize: 12),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ListView.builder(
                itemCount: provider.buzzerLogs.length,
                itemBuilder: (context, index) {
                  final log = provider.buzzerLogs[index];
                  return ListTile(
                    dense: true,
                    leading: CircleAvatar(
                      radius: 10,
                      backgroundColor: Colors.white24,
                      child: Text('${index + 1}', style: const TextStyle(color: Colors.white, fontSize: 10)),
                    ),
                    title: Text(log.username, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    trailing: Text(
                      '${log.pressedAt.difference(provider.buzzerLogs.first.pressedAt).inMilliseconds} ms',
                      style: const TextStyle(color: Colors.white70),
                    ),
                  );
                },
              ),
            )
          ]
        ],
      );
    }

    // 2. Someone won buzzer, check if answered
    final winnerName = room.buzzerWinnerName ?? 'Peserta';

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.amber.shade700,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.star, color: Colors.white),
              const SizedBox(width: 8),
              Text(
                'Buzzer Tercepat: $winnerName',
                style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        if (!room.answerSubmitted) ...[
          const CircularProgressIndicator(color: Colors.white),
          const SizedBox(height: 16),
          Text(
            'Menunggu jawaban dari $winnerName...',
            style: const TextStyle(color: Colors.white70, fontSize: 16),
          ),
        ] else ...[
          // Answer submitted! Show result
          Icon(
            room.answerCorrect == true ? Icons.check_circle_outline : Icons.cancel_outlined,
            size: 80,
            color: room.answerCorrect == true ? Colors.greenAccent : Colors.redAccent,
          ),
          const SizedBox(height: 12),
          Text(
            room.answerCorrect == true ? 'JAWABAN BENAR!' : 'JAWABAN SALAH!',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: room.answerCorrect == true ? Colors.greenAccent : Colors.redAccent,
            ),
          ),
          const SizedBox(height: 20),
          if (room.answerCorrect == false) ...[
            const Text(
              'Pilihan Tindakan:',
              style: TextStyle(color: Colors.white70),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.amber.shade800),
                  onPressed: () => provider.passToNextFastest(),
                  child: const Text('Kesempatan Tercepat Berikutnya', style: TextStyle(color: Colors.white)),
                ),
              ],
            )
          ]
        ]
      ],
    );
  }
}

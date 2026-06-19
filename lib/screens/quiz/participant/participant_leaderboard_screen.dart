import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/quiz_provider.dart';
import '../../../providers/audio_provider.dart';

class ParticipantLeaderboardScreen extends StatelessWidget {
  const ParticipantLeaderboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<QuizProvider>(context);

    // Sort participants by score desc
    final players = List.from(provider.participants);
    players.sort((a, b) => b.score.compareTo(a.score));

    final String userId = provider.currentUserId ?? '';
    final myIndex = players.indexWhere((p) => p.userId == userId);
    final myRank = myIndex != -1 ? myIndex + 1 : 0;
    final myScore = myIndex != -1 ? players[myIndex].score : 0;

    return Scaffold(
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
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 20),
                const Icon(Icons.emoji_events, size: 90, color: Colors.amber),
                const SizedBox(height: 12),
                const Text(
                  'KUIS SELESAI!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: 20),

                // Personal Score Card
                Card(
                  color: Colors.white.withOpacity(0.25),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        Column(
                          children: [
                            const Text('Skor Anda', style: TextStyle(color: Colors.white70, fontSize: 14)),
                            const SizedBox(height: 4),
                            Text(
                              '$myScore Poin',
                              style: const TextStyle(color: Colors.amber, fontSize: 24, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                        Container(width: 1, height: 40, color: Colors.white24),
                        Column(
                          children: [
                            const Text('Peringkat Anda', style: TextStyle(color: Colors.white70, fontSize: 14)),
                            const SizedBox(height: 4),
                            Text(
                              myRank > 0 ? '#$myRank' : '-',
                              style: const TextStyle(color: Colors.tealAccent, fontSize: 24, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Klasemen Akhir Kuis',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16, color: Colors.white70, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: players.isEmpty
                      ? const Center(
                          child: Text(
                            'Tidak ada data peringkat',
                            style: TextStyle(color: Colors.white70),
                          ),
                        )
                      : ListView.builder(
                          itemCount: players.length,
                          itemBuilder: (context, index) {
                            final player = players[index];
                            final isMe = player.userId == userId;
                            final isTop3 = index < 3;
                            Color medalColor = Colors.transparent;

                            if (index == 0) medalColor = Colors.amber;
                            if (index == 1) medalColor = Colors.grey.shade300;
                            if (index == 2) medalColor = Colors.amber.shade800;

                            return Card(
                              color: isMe
                                  ? Colors.tealAccent.withOpacity(0.2)
                                  : Colors.white.withOpacity(isTop3 ? 0.2 : 0.1),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                                side: isMe ? const BorderSide(color: Colors.tealAccent, width: 2) : BorderSide.none,
                              ),
                              margin: const EdgeInsets.only(bottom: 12),
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: isTop3 ? medalColor : Colors.white24,
                                  child: isTop3
                                      ? const Icon(Icons.workspace_premium, color: Colors.black)
                                      : Text(
                                          '${index + 1}',
                                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                                        ),
                                ),
                                title: Text(
                                  player.username + (isMe ? ' (Anda)' : ''),
                                  style: TextStyle(
                                    color: isMe ? Colors.tealAccent : Colors.white,
                                    fontWeight: (isTop3 || isMe) ? FontWeight.bold : FontWeight.normal,
                                    fontSize: 16,
                                  ),
                                ),
                                trailing: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: Colors.white24,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    '${player.score} Pts',
                                    style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.tealAccent.shade700,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  onPressed: () {
                    Provider.of<AudioProvider>(context, listen: false).playMainMenuMusic();
                    provider.leaveRoom();
                    Navigator.pop(context);
                  },
                  child: const Text(
                    'KEMBALI KE DASHBOARD',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

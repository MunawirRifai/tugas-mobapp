import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../../providers/quiz_provider.dart';
import '../../../providers/audio_provider.dart';
import '../../../models/participant_model.dart';
import 'host_quiz_screen.dart';

class HostWaitingRoomScreen extends StatefulWidget {
  const HostWaitingRoomScreen({super.key});

  @override
  State<HostWaitingRoomScreen> createState() => _HostWaitingRoomScreenState();
}

class _HostWaitingRoomScreenState extends State<HostWaitingRoomScreen> {
  late AudioProvider _audioProvider;
  bool _isStartingQuiz = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _audioProvider = Provider.of<AudioProvider>(context, listen: false);
      _audioProvider.playLobbyMusic();
    });
  }

  @override
  void dispose() {
    if (!_isStartingQuiz) {
      _audioProvider.playMainMenuMusic();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<QuizProvider>(context);
    final audioProvider = Provider.of<AudioProvider>(context);
    final room = provider.currentRoom;

    if (room == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Lobby Room')),
        body: const Center(child: Text('Error: Room data not loaded.')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(room.name),
        backgroundColor: Colors.amber.shade700,
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            provider.leaveRoom();
            Navigator.pop(context);
          },
        ),
        actions: [
          IconButton(
            icon: Icon(audioProvider.isMuted ? Icons.volume_off : Icons.volume_up),
            onPressed: () => audioProvider.toggleMute(),
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.deepPurple, Colors.indigo],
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
                 Card(
                  color: Colors.white.withOpacity(0.1),
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24.0),
                    child: Column(
                      children: [
                        const Text(
                          'KODE ROOM UNTUK GABUNG:',
                          style: TextStyle(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          room.code,
                          style: const TextStyle(
                            color: Colors.amber,
                            fontSize: 48,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 4,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: QrImageView(
                            data: room.code,
                            version: QrVersions.auto,
                            size: 150.0,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Peserta Bergabung',
                      style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white24,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${provider.participants.length} Pemain',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: provider.participants.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: const [
                              CircularProgressIndicator(color: Colors.amber),
                              SizedBox(height: 16),
                              Text(
                                'Menunggu peserta bergabung...',
                                style: TextStyle(color: Colors.white70, fontSize: 16),
                              ),
                            ],
                          ),
                        )
                      : GridView.builder(
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                            childAspectRatio: 2.5,
                          ),
                          itemCount: provider.participants.length,
                          itemBuilder: (context, index) {
                            final player = provider.participants[index];
                            return Container(
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.white24),
                              ),
                              child: Stack(
                                children: [
                                  Center(
                                    child: Padding(
                                      padding: const EdgeInsets.only(left: 12.0, right: 32.0),
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          const Icon(Icons.person, color: Colors.amber, size: 20),
                                          const SizedBox(width: 8),
                                          Flexible(
                                            child: Text(
                                              player.username,
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 16,
                                                fontWeight: FontWeight.bold,
                                              ),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    top: 4,
                                    right: 4,
                                    child: GestureDetector(
                                      onTap: () {
                                        _showKickConfirmation(context, provider, player);
                                      },
                                      child: Container(
                                        padding: const EdgeInsets.all(4),
                                        decoration: BoxDecoration(
                                          color: Colors.red.withOpacity(0.8),
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(
                                          Icons.close,
                                          color: Colors.white,
                                          size: 14,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.amber.shade700,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  onPressed: provider.participants.isEmpty
                      ? null
                      : () async {
                          await provider.startQuiz();
                          if (context.mounted) {
                            setState(() {
                              _isStartingQuiz = true;
                            });
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const HostQuizScreen(),
                              ),
                            );
                          }
                        },
                  child: const Text(
                     'MULAI KUIS',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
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

  void _showKickConfirmation(BuildContext context, QuizProvider provider, ParticipantModel player) {
    showDialog(
      context: context,
      builder: (BuildContext ctx) {
        return AlertDialog(
          title: const Text('Keluarkan Pemain'),
          content: Text('Apakah Anda yakin ingin mengeluarkan ${player.username} dari room?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Batal'),
            ),
            TextButton(
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              onPressed: () async {
                Navigator.pop(ctx);
                try {
                  await provider.kickParticipant(player.userId);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('${player.username} telah dikeluarkan.')),
                    );
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Gagal mengeluarkan: ${e.toString()}'),
                        backgroundColor: Colors.redAccent,
                      ),
                    );
                  }
                }
              },
              child: const Text('Keluarkan'),
            ),
          ],
        );
      },
    );
  }
}

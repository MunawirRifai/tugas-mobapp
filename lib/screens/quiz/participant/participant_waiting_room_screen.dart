import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/quiz_provider.dart';
import '../../../providers/audio_provider.dart';
import 'participant_quiz_screen.dart';

class ParticipantWaitingRoomScreen extends StatefulWidget {
  const ParticipantWaitingRoomScreen({super.key});

  @override
  State<ParticipantWaitingRoomScreen> createState() => _ParticipantWaitingRoomScreenState();
}

class _ParticipantWaitingRoomScreenState extends State<ParticipantWaitingRoomScreen> {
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
        appBar: AppBar(title: const Text('Lobby')),
        body: const Center(child: Text('Error: Room data lost.')),
      );
    }

    // Detect if current user has been kicked by the host
    if (provider.hasBeenKicked) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        provider.leaveRoom();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Anda telah dikeluarkan dari room oleh Host.'),
            backgroundColor: Colors.redAccent,
          ),
        );
        Navigator.pop(context);
      });
    }

    // Auto navigate when room becomes active
    if (room.status == 'active' && !_isStartingQuiz) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() {
            _isStartingQuiz = true;
          });
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const ParticipantQuizScreen()),
          );
        }
      });
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(room.name),
        backgroundColor: Colors.teal,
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
                const Icon(
                  Icons.loop_rounded,
                  size: 60,
                  color: Colors.tealAccent,
                ),
                const SizedBox(height: 16),
                const Text(
                  'ANDA TELAH BERGABUNG!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Harap tunggu hingga Host memulai kuis.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white70, fontSize: 15),
                ),
                const SizedBox(height: 32),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Pemain Lainnya',
                      style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      '${provider.participants.length} Pemain',
                      style: const TextStyle(color: Colors.tealAccent, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: provider.participants.isEmpty
                      ? const Center(child: CircularProgressIndicator(color: Colors.tealAccent))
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
                            final isMe = player.userId == provider.currentUserId;

                            return Container(
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: isMe ? Colors.tealAccent.withOpacity(0.2) : Colors.white.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: isMe ? Colors.tealAccent : Colors.white24,
                                  width: isMe ? 2 : 1,
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.person,
                                    color: isMe ? Colors.tealAccent : Colors.grey.shade300,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 8),
                                  Flexible(
                                    child: Text(
                                      player.username + (isMe ? ' (Anda)' : ''),
                                      style: TextStyle(
                                        color: isMe ? Colors.tealAccent : Colors.white,
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Kuis akan otomatis dimulai di layar Anda.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white38, fontSize: 12),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

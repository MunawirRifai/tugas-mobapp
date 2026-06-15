import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class QuizHistoryScreen extends StatefulWidget {
  const QuizHistoryScreen({super.key});

  @override
  State<QuizHistoryScreen> createState() => _QuizHistoryScreenState();
}

class _QuizHistoryScreenState extends State<QuizHistoryScreen> {
  bool _isLoading = true;
  List<Map<String, dynamic>> _historyRooms = [];
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchHistory();
  }

  Future<void> _fetchHistory() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final currentUserId = Supabase.instance.client.auth.currentUser?.id;
      final response = await Supabase.instance.client
          .from('rooms')
          .select('*, participants(*)')
          .eq('status', 'finished')
          .order('created_at', ascending: false);

      final list = List<Map<String, dynamic>>.from(response);
      List<Map<String, dynamic>> filteredRooms = [];
      if (currentUserId != null) {
        filteredRooms = list.where((room) {
          final hostId = room['host_id'];
          if (hostId == currentUserId) return true;

          final participants = room['participants'] as List? ?? [];
          return participants.any((p) => p['user_id'] == currentUserId);
        }).toList();
      } else {
        filteredRooms = list;
      }

      if (mounted) {
        setState(() {
          _historyRooms = filteredRooms;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  String _formatDate(String dateStr) {
    try {
      final dt = DateTime.parse(dateStr).toLocal();
      const months = [
        'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
      ];
      return '${dt.day} ${months[dt.month - 1]} ${dt.year}, ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return dateStr;
    }
  }

  Map<String, dynamic> _calculateStats() {
    int totalRooms = _historyRooms.length;
    int totalParticipants = 0;
    int highestScore = 0;
    String topPlayer = '-';

    for (var room in _historyRooms) {
      final participants = room['participants'] as List? ?? [];
      totalParticipants += participants.length;
      for (var p in participants) {
        int score = p['score'] as int? ?? 0;
        if (score > highestScore) {
          highestScore = score;
          topPlayer = p['username'] as String? ?? '-';
        }
      }
    }

    return {
      'totalRooms': totalRooms,
      'totalParticipants': totalParticipants,
      'highestScore': highestScore,
      'topPlayer': topPlayer,
    };
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
          ),
        ),
      );
    }

    if (_errorMessage != null) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline_rounded, size: 70, color: Colors.redAccent),
                const SizedBox(height: 16),
                const Text(
                  'Gagal memuat riwayat kuis',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  _errorMessage!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
                  onPressed: _fetchHistory,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Coba Lagi', style: TextStyle(color: Colors.white)),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final stats = _calculateStats();

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      body: RefreshIndicator(
        onRefresh: _fetchHistory,
        color: Colors.blue,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            // Statistics Cards
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Statistik Permainan',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _buildStatCard(
                            title: 'Total Game',
                            value: stats['totalRooms'].toString(),
                            icon: Icons.sports_esports_rounded,
                            color: Colors.blue,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildStatCard(
                            title: 'Skor Tertinggi',
                            value: '${stats['highestScore']} pts',
                            subtitle: 'Oleh: ${stats['topPlayer']}',
                            icon: Icons.emoji_events_rounded,
                            color: Colors.amber.shade700,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // History List Header
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Riwayat Kuis Selesai',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
                    ),
                    Text(
                      '${_historyRooms.length} Room',
                      style: TextStyle(color: Colors.grey.shade600, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
            ),

            // Empty state helper
            if (_historyRooms.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.history_rounded, size: 70, color: Colors.grey.shade400),
                        const SizedBox(height: 16),
                        const Text(
                          'Belum Ada Riwayat Kuis',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Kuis yang sudah selesai dimainkan akan muncul di sini beserta peringkat pemenangnya.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.all(20),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final room = _historyRooms[index];
                      final participants = List<Map<String, dynamic>>.from(room['participants'] as List? ?? []);
                      
                      // Sort participants by score descending
                      participants.sort((a, b) => (b['score'] as int? ?? 0).compareTo(a['score'] as int? ?? 0));

                      return Card(
                        margin: const EdgeInsets.only(bottom: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        elevation: 3,
                        shadowColor: Colors.black12,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: ExpansionTile(
                            leading: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Colors.blue.shade50,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.emoji_events_rounded, color: Colors.blue, size: 24),
                            ),
                            title: Text(
                              room['name'] ?? 'Room Tanpa Nama',
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                            subtitle: Text(
                              'Kode: ${room['code']} | ${_formatDate(room['created_at'])}',
                              style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                            ),
                            childrenPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              const Text(
                                'Leaderboard Akhir:',
                                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.black54),
                              ),
                              const SizedBox(height: 10),
                              if (participants.isEmpty)
                                Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                                  child: Text(
                                    'Tidak ada peserta yang bergabung.',
                                    style: TextStyle(color: Colors.grey.shade500, fontStyle: FontStyle.italic),
                                  ),
                                )
                              else
                                ...List.generate(participants.length, (pIndex) {
                                  final p = participants[pIndex];
                                  final rank = pIndex + 1;
                                  final isTop3 = rank <= 3;
                                  final score = p['score'] as int? ?? 0;

                                  Color rankColor = Colors.grey.shade700;
                                  Color bgRankColor = Colors.grey.shade100;
                                  if (rank == 1) {
                                    rankColor = Colors.amber.shade900;
                                    bgRankColor = Colors.amber.shade100;
                                  } else if (rank == 2) {
                                    rankColor = Colors.grey.shade800;
                                    bgRankColor = Colors.blueGrey.shade100;
                                  } else if (rank == 3) {
                                    rankColor = Colors.orange.shade800;
                                    bgRankColor = Colors.orange.shade100;
                                  }

                                  return Container(
                                    margin: const EdgeInsets.only(bottom: 8),
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                    decoration: BoxDecoration(
                                      color: isTop3 ? bgRankColor.withOpacity(0.4) : Colors.white,
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(
                                        color: isTop3 ? bgRankColor : Colors.grey.shade200,
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        // Rank badge
                                        Container(
                                          width: 28,
                                          height: 28,
                                          alignment: Alignment.center,
                                          decoration: BoxDecoration(
                                            color: bgRankColor,
                                            shape: BoxShape.circle,
                                          ),
                                          child: Text(
                                            rank.toString(),
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              color: rankColor,
                                              fontSize: 14,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        // Username
                                        Expanded(
                                          child: Text(
                                            p['username'] ?? 'Player',
                                            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                                          ),
                                        ),
                                        // Score
                                        Text(
                                          '$score Poin',
                                          style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue),
                                        ),
                                      ],
                                    ),
                                  );
                                }),
                            ],
                          ),
                        ),
                      );
                    },
                    childCount: _historyRooms.length,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    String? subtitle,
    required IconData icon,
    required Color color,
  }) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 3,
      shadowColor: color.withOpacity(0.2),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(fontSize: 10, color: Colors.grey.shade500, fontStyle: FontStyle.italic),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

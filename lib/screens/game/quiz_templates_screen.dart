import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import './single_player_quiz_screen.dart';
import './create_template_screen.dart';

final List<Map<String, dynamic>> staticQuizTemplates = [
  {
    'title': 'Kuis Pengetahuan Umum',
    'icon_name': 'public',
    'color_name': 'orange',
    'description': 'Tantang wawasan Anda mengenai geografi, sejarah, dan fakta menarik di seluruh dunia!',
    'questions': [
      {
        'pertanyaan': 'Apa nama ibu kota negara Indonesia?',
        'pilihan_a': 'Jakarta',
        'pilihan_b': 'Bandung',
        'pilihan_c': 'Surabaya',
        'pilihan_d': 'Nusantara',
        'jawaban_benar': 'D',
        'poin': 10,
      },
      {
        'pertanyaan': 'Siapakah presiden pertama Republik Indonesia?',
        'pilihan_a': 'Moh Hatta',
        'pilihan_b': 'Soekarno',
        'pilihan_c': 'Soeharto',
        'pilihan_d': 'BJ Habibie',
        'jawaban_benar': 'B',
        'poin': 10,
      },
      {
        'pertanyaan': 'Planet terdekat dari matahari adalah?',
        'pilihan_a': 'Venus',
        'pilihan_b': 'Mars',
        'pilihan_c': 'Merkurius',
        'pilihan_d': 'Bumi',
        'jawaban_benar': 'C',
        'poin': 10,
      },
      {
        'pertanyaan': 'Lagu Kebangsaan Indonesia adalah?',
        'pilihan_a': 'Indonesia Pusaka',
        'pilihan_b': 'Indonesia Raya',
        'pilihan_c': 'Bagimu Negeri',
        'pilihan_d': 'Garuda Pancasila',
        'jawaban_benar': 'B',
        'poin': 10,
      },
      {
        'pertanyaan': 'Mata uang resmi negara Jepang adalah?',
        'pilihan_a': 'Won',
        'pilihan_b': 'Dollar',
        'pilihan_c': 'Ringgit',
        'pilihan_d': 'Yen',
        'jawaban_benar': 'D',
        'poin': 10,
      },
      {
        'pertanyaan': 'Samudra terluas di dunia adalah?',
        'pilihan_a': 'Samudra Pasifik',
        'pilihan_b': 'Samudra Atlantik',
        'pilihan_c': 'Samudra Hindia',
        'pilihan_d': 'Samudra Arktik',
        'jawaban_benar': 'A',
        'poin': 10,
      },
      {
        'pertanyaan': 'Benua terbesar di dunia adalah?',
        'pilihan_a': 'Benua Afrika',
        'pilihan_b': 'Benua Asia',
        'pilihan_c': 'Benua Amerika',
        'pilihan_d': 'Benua Eropa',
        'jawaban_benar': 'B',
        'poin': 10,
      },
      {
        'pertanyaan': 'Gunung tertinggi di dunia adalah?',
        'pilihan_a': 'Gunung Kilimanjaro',
        'pilihan_b': 'Gunung Fuji',
        'pilihan_c': 'Gunung Everest',
        'pilihan_d': 'Gunung Jayawijaya',
        'jawaban_benar': 'C',
        'poin': 10,
      },
      {
        'pertanyaan': 'Logam mulia berwarna kuning yang sangat berharga adalah?',
        'pilihan_a': 'Emas',
        'pilihan_b': 'Perak',
        'pilihan_c': 'Tembaga',
        'pilihan_d': 'Perunggu',
        'jawaban_benar': 'A',
        'poin': 10,
      },
      {
        'pertanyaan': 'Hewan mamalia terbesar di dunia adalah?',
        'pilihan_a': 'Gajah Sumatra',
        'pilihan_b': 'Jerapah',
        'pilihan_c': 'Hiu Putih',
        'pilihan_d': 'Paus Biru',
        'jawaban_benar': 'D',
        'poin': 10,
      },
    ]
  },
  {
    'title': 'Kuis Flutter & Dart',
    'icon_name': 'code',
    'color_name': 'blue',
    'description': 'Kuis mengenai pemrograman Dart dan pengembangan aplikasi menggunakan SDK Flutter.',
    'questions': [
      {
        'pertanyaan': 'Apa bahasa pemrograman utama yang digunakan dalam Flutter?',
        'pilihan_a': 'Java',
        'pilihan_b': 'Python',
        'pilihan_c': 'Dart',
        'pilihan_d': 'JavaScript',
        'jawaban_benar': 'C',
        'poin': 10,
      },
      {
        'pertanyaan': 'Widget apa yang digunakan untuk membuat susunan item secara vertikal?',
        'pilihan_a': 'Row',
        'pilihan_b': 'Column',
        'pilihan_c': 'Stack',
        'pilihan_d': 'ListView',
        'jawaban_benar': 'B',
        'poin': 10,
      },
      {
        'pertanyaan': 'Method mana yang dipanggil pertama kali saat StatefulWidget dibuat?',
        'pilihan_a': 'build',
        'pilihan_b': 'initState',
        'pilihan_c': 'dispose',
        'pilihan_d': 'setState',
        'jawaban_benar': 'B',
        'poin': 10,
      },
      {
        'pertanyaan': 'Siapakah pengembang utama dari framework Flutter?',
        'pilihan_a': 'Apple',
        'pilihan_b': 'Microsoft',
        'pilihan_c': 'Facebook',
        'pilihan_d': 'Google',
        'jawaban_benar': 'D',
        'poin': 10,
      },
      {
        'pertanyaan': "Fungsi utama dari keyword 'async' and 'await' di Dart adalah?",
        'pilihan_a': 'Sinkronisasi UI',
        'pilihan_b': 'Pemrograman Asinkron',
        'pilihan_c': 'OOP',
        'pilihan_d': 'Styling',
        'jawaban_benar': 'B',
        'poin': 10,
      },
      {
        'pertanyaan': 'Folder mana di proyek Flutter yang menyimpan konfigurasi dependencies dan aset?',
        'pilihan_a': 'pubspec.yaml',
        'pilihan_b': 'android/',
        'pilihan_c': 'build/',
        'pilihan_d': 'lib/',
        'jawaban_benar': 'A',
        'poin': 10,
      },
      {
        'pertanyaan': "Apa kegunaan utama dari command 'flutter run'?",
        'pilihan_a': 'Membuat proyek baru',
        'pilihan_b': 'Menginstal SDK Flutter',
        'pilihan_c': 'Menjalankan aplikasi',
        'pilihan_d': 'Menghapus cache build',
        'jawaban_benar': 'C',
        'poin': 10,
      },
      {
        'pertanyaan': 'Jenis widget yang tidak dapat berubah state-nya setelah dibuat adalah?',
        'pilihan_a': 'StatelessWidget',
        'pilihan_b': 'StatefulWidget',
        'pilihan_c': 'InheritedWidget',
        'pilihan_d': 'State',
        'jawaban_benar': 'A',
        'poin': 10,
      },
      {
        'pertanyaan': 'Widget mana yang digunakan untuk memberikan padding/jarak di sekeliling widget anaknya?',
        'pilihan_a': 'Container',
        'pilihan_b': 'Padding',
        'pilihan_c': 'Center',
        'pilihan_d': 'SizedBox',
        'jawaban_benar': 'B',
        'poin': 10,
      },
      {
        'pertanyaan': "Fungsi dari method 'setState' pada StatefulWidget adalah?",
        'pilihan_a': 'Menghapus widget',
        'pilihan_b': 'Menginisialisasi state awal',
        'pilihan_c': 'Memperbarui UI dengan state baru',
        'pilihan_d': 'Mengambil data dari API',
        'jawaban_benar': 'C',
        'poin': 10,
      },
    ]
  },
  {
    'title': 'Kuis Matematika & Logika',
    'icon_name': 'calculate',
    'color_name': 'teal',
    'description': 'Uji kecepatan berpikir logis dan matematis dengan persoalan angka sederhana.',
    'questions': [
      {
        'pertanyaan': 'Berapakah hasil dari 12 x 12 + 6?',
        'pilihan_a': '144',
        'pilihan_b': '150',
        'pilihan_c': '138',
        'pilihan_d': '156',
        'jawaban_benar': 'B',
        'poin': 10,
      },
      {
        'pertanyaan': 'Sebuah segitiga memiliki alas 10 cm and tinggi 8 cm, berapakah luasnya?',
        'pilihan_a': '80 cm2',
        'pilihan_b': '40 cm2',
        'pilihan_c': '20 cm2',
        'pilihan_d': '18 cm2',
        'jawaban_benar': 'B',
        'poin': 10,
      },
      {
        'pertanyaan': 'Jika x + 5 = 12, berapakah nilai x?',
        'pilihan_a': '5',
        'pilihan_b': '7',
        'pilihan_c': '8',
        'pilihan_d': '9',
        'jawaban_benar': 'B',
        'poin': 10,
      },
      {
        'pertanyaan': 'Angka berikutnya dalam urutan: 2, 4, 8, 16, adalah?',
        'pilihan_a': '20',
        'pilihan_b': '24',
        'pilihan_c': '30',
        'pilihan_d': '32',
        'jawaban_benar': 'D',
        'poin': 10,
      },
      {
        'pertanyaan': 'Berapakah hasil bagi 100 dengan 4?',
        'pilihan_a': '20',
        'pilihan_b': '25',
        'pilihan_c': '30',
        'pilihan_d': '50',
        'jawaban_benar': 'B',
        'poin': 10,
      },
      {
        'pertanyaan': 'Hasil dari 5 + 3 x 2 adalah?',
        'pilihan_a': '16',
        'pilihan_b': '13',
        'pilihan_c': '11',
        'pilihan_d': '10',
        'jawaban_benar': 'C',
        'poin': 10,
      },
      {
        'pertanyaan': 'Jika sepasang sepatu seharga Rp 150.000 diskon 20%, berapakah harga setelah diskon?',
        'pilihan_a': 'Rp 120.000',
        'pilihan_b': 'Rp 130.000',
        'pilihan_c': 'Rp 100.000',
        'pilihan_d': 'Rp 140.000',
        'jawaban_benar': 'A',
        'poin': 10,
      },
      {
        'pertanyaan': 'Berapakah hasil dari akar kuadrat dari 81?',
        'pilihan_a': '8',
        'pilihan_b': '9',
        'pilihan_c': '7',
        'pilihan_d': '10',
        'jawaban_benar': 'B',
        'poin': 10,
      },
      {
        'pertanyaan': 'Sebuah dadu dilempar sekali, berapakah peluang munculnya angka genap?',
        'pilihan_a': '1/3',
        'pilihan_b': '1/6',
        'pilihan_c': '1/2',
        'pilihan_d': '2/3',
        'jawaban_benar': 'C',
        'poin': 10,
      },
      {
        'pertanyaan': 'Jika 3x = 21, berapakah nilai x?',
        'pilihan_a': '7',
        'pilihan_b': '6',
        'pilihan_c': '8',
        'pilihan_d': '9',
        'jawaban_benar': 'A',
        'poin': 10,
      },
    ]
  }
];

class QuizTemplatesScreen extends StatefulWidget {
  const QuizTemplatesScreen({super.key});

  @override
  State<QuizTemplatesScreen> createState() => _QuizTemplatesScreenState();
}

class _QuizTemplatesScreenState extends State<QuizTemplatesScreen> {
  List<Map<String, dynamic>> _customTemplates = [];
  bool _isLoading = false;

  final Map<String, Color> _colors = {
    'orange': Colors.orange,
    'blue': Colors.blue,
    'teal': Colors.teal,
    'purple': Colors.purple,
    'red': Colors.red,
  };

  final Map<String, IconData> _icons = {
    'public': Icons.public_rounded,
    'code': Icons.code_rounded,
    'calculate': Icons.calculate_rounded,
    'book': Icons.book_rounded,
    'star': Icons.star_rounded,
  };

  @override
  void initState() {
    super.initState();
    _loadCustomTemplates();
  }

  Future<void> _loadCustomTemplates() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final response = await Supabase.instance.client
          .from('quiz_templates')
          .select()
          .order('created_at', ascending: false);

      if (mounted) {
        setState(() {
          _customTemplates = List<Map<String, dynamic>>.from(response);
        });
      }
    } catch (e) {
      debugPrint('Error loading custom templates: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _deleteTemplate(String templateId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Template?'),
        content: const Text('Template kuis ini akan dihapus secara permanen.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await Supabase.instance.client.from('quiz_templates').delete().eq('id', templateId);
        _loadCustomTemplates();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Template berhasil dihapus'), backgroundColor: Colors.green),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Gagal menghapus template: $e'), backgroundColor: Colors.red),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> allTemplates = [];
    
    // Add static templates
    allTemplates.addAll(staticQuizTemplates);

    // Add fetched dynamic templates
    allTemplates.addAll(_customTemplates);

    final currentUserId = Supabase.instance.client.auth.currentUser?.id;

    return Scaffold(
      body: _isLoading && allTemplates.length <= staticQuizTemplates.length
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadCustomTemplates,
              child: ListView.builder(
                padding: const EdgeInsets.all(20),
                itemCount: allTemplates.length,
                itemBuilder: (context, index) {
                  final template = allTemplates[index];
                  
                  // Map color and icon
                  final colorName = template['color_name'] ?? 'orange';
                  final iconName = template['icon_name'] ?? 'public';
                  
                  final color = _colors[colorName] ?? Colors.orange;
                  final iconData = _icons[iconName] ?? Icons.public_rounded;
                  
                  final questions = template['questions'] as List;
                  final isCustom = template.containsKey('id');
                  final canDelete = isCustom && template['creator_id'] == currentUserId;

                  return Card(
                    margin: const EdgeInsets.only(bottom: 20),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    elevation: 4,
                    shadowColor: color.withOpacity(0.1),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: ExpansionTile(
                        leading: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: color.withOpacity(0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(iconData, color: color, size: 28),
                        ),
                        title: Row(
                          children: [
                            Expanded(
                              child: Text(
                                template['title'] ?? 'Kuis Tanpa Nama',
                                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                              ),
                            ),
                            if (isCustom)
                              Container(
                                margin: const EdgeInsets.only(left: 8),
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: Colors.blue.shade100,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  'Kustom',
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: Colors.blue.shade900,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        subtitle: Text(
                          '${questions.length} Soal | ${template['description'] ?? ''}',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                        ),
                        trailing: canDelete
                            ? IconButton(
                                icon: const Icon(Icons.delete_outline, color: Colors.red),
                                onPressed: () => _deleteTemplate(template['id']),
                              )
                            : null,
                        childrenPadding: const EdgeInsets.all(16),
                        expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Text(
                            'Pratinjau Soal:',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                          ),
                          const SizedBox(height: 10),
                          ...List.generate(questions.length, (qIndex) {
                            final q = questions[qIndex];
                            return Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.grey.shade100,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.grey.shade200),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${qIndex + 1}. ${q['pertanyaan']}',
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                  ),
                                  const SizedBox(height: 8),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 4,
                                    children: [
                                      _buildChoiceBadge('A', q['pilihan_a'] ?? '', false),
                                      _buildChoiceBadge('B', q['pilihan_b'] ?? '', false),
                                      _buildChoiceBadge('C', q['pilihan_c'] ?? '', false),
                                      _buildChoiceBadge('D', q['pilihan_d'] ?? '', false),
                                    ],
                                  ),
                                ],
                              ),
                            );
                          }),
                          const SizedBox(height: 16),
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: color,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                              elevation: 4,
                              shadowColor: color.withOpacity(0.4),
                            ),
                            icon: const Icon(Icons.play_circle_fill, size: 22),
                            label: const Text(
                              'Mulai Sekarang',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => SinglePlayerQuizScreen(
                                    quizTitle: template['title'] ?? 'Kuis',
                                    themeColor: color,
                                    questions: List<Map<String, dynamic>>.from(template['questions']),
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.amber.shade700,
        foregroundColor: Colors.white,
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const CreateTemplateScreen()),
          ).then((result) {
            if (result == true) {
              _loadCustomTemplates();
            }
          });
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildChoiceBadge(String opt, String text, bool isCorrect) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: isCorrect ? Colors.green.shade50 : Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: isCorrect ? Colors.green.shade300 : Colors.grey.shade300),
      ),
      child: Text(
        '$opt: $text',
        style: TextStyle(
          fontSize: 12,
          fontWeight: isCorrect ? FontWeight.bold : FontWeight.normal,
          color: isCorrect ? Colors.green.shade800 : Colors.black87,
        ),
      ),
    );
  }
}

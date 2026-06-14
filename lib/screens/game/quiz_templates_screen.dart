import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tubes_mobapp/providers/quiz_provider.dart';
import 'package:tubes_mobapp/screens/quiz/host/host_waiting_room_screen.dart';

final List<Map<String, dynamic>> quizTemplates = [
  {
    'title': 'Kuis Pengetahuan Umum',
    'icon': Icons.public_rounded,
    'color': Colors.orange,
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
    ]
  },
  {
    'title': 'Kuis Flutter & Dart',
    'icon': Icons.code_rounded,
    'color': Colors.blue,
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
        'pertanyaan': 'Fungsi utama dari keyword \'async\' dan \'await\' di Dart adalah?',
        'pilihan_a': 'Sinkronisasi UI',
        'pilihan_b': 'Pemrograman Asinkron',
        'pilihan_c': 'OOP',
        'pilihan_d': 'Styling',
        'jawaban_benar': 'B',
        'poin': 10,
      },
    ]
  },
  {
    'title': 'Kuis Matematika & Logika',
    'icon': Icons.calculate_rounded,
    'color': Colors.teal,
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
        'pertanyaan': 'Sebuah segitiga memiliki alas 10 cm dan tinggi 8 cm, berapakah luasnya?',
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
    ]
  }
];

class QuizTemplatesScreen extends StatelessWidget {
  const QuizTemplatesScreen({super.key});

  void _startQuizFromTemplate(BuildContext context, Map<String, dynamic> template) {
    final nameController = TextEditingController(text: '${template['title']} Room');
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text(
            'Buat Room Kuis',
            style: TextStyle(fontWeight: FontWeight.bold, color: template['color']),
          ),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Beri nama room kuis untuk template ini:',
                  style: TextStyle(color: Colors.grey.shade600),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: nameController,
                  decoration: InputDecoration(
                    labelText: 'Nama Room Kuis',
                    prefixIcon: Icon(Icons.campaign, color: template['color']),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  validator: (v) => v == null || v.trim().isEmpty ? 'Nama room wajib diisi' : null,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: template['color'],
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () async {
                if (!formKey.currentState!.validate()) return;
                Navigator.pop(context); // close input dialog

                // Show loading dialog
                showDialog(
                  context: context,
                  barrierDismissible: false,
                  builder: (context) => Center(
                    child: Card(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(template['color'])),
                            const SizedBox(width: 20),
                            const Text('Membuat room & soal...', style: TextStyle(fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                    ),
                  ),
                );

                final provider = Provider.of<QuizProvider>(context, listen: false);
                provider.clearError();

                final code = await provider.createRoomWithQuestions(
                  nameController.text.trim(),
                  List<Map<String, dynamic>>.from(template['questions']),
                );

                if (context.mounted) {
                  Navigator.pop(context); // close loading dialog
                  
                  if (code != null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Room kuis "${nameController.text}" berhasil dibuat!'),
                        backgroundColor: Colors.green,
                      ),
                    );

                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const HostWaitingRoomScreen(),
                      ),
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Gagal membuat room: ${provider.errorMessage ?? "Error tidak diketahui"}'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                }
              },
              child: const Text('Mulai Kuis', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          color: Colors.grey.shade50,
        ),
        child: ListView.builder(
          padding: const EdgeInsets.all(20),
          itemCount: quizTemplates.length,
          itemBuilder: (context, index) {
            final template = quizTemplates[index];
            final color = template['color'] as Color;
            final questions = template['questions'] as List;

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
                    child: Icon(template['icon'], color: color, size: 28),
                  ),
                  title: Text(
                    template['title'],
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    '${questions.length} Soal | ${template['description']}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                  ),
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
                                _buildChoiceBadge('A', q['pilihan_a'], q['jawaban_benar'] == 'A'),
                                _buildChoiceBadge('B', q['pilihan_b'], q['jawaban_benar'] == 'B'),
                                _buildChoiceBadge('C', q['pilihan_c'], q['jawaban_benar'] == 'C'),
                                _buildChoiceBadge('D', q['pilihan_d'], q['jawaban_benar'] == 'D'),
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
                        'Mulai Kuis dengan Template Ini',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      onPressed: () => _startQuizFromTemplate(context, template),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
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

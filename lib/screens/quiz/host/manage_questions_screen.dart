import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../models/question_model.dart';
import '../../../providers/quiz_provider.dart';

class ManageQuestionsScreen extends StatefulWidget {
  final String roomId;
  final String roomName;

  const ManageQuestionsScreen({
    super.key,
    required this.roomId,
    required this.roomName,
  });

  @override
  State<ManageQuestionsScreen> createState() => _ManageQuestionsScreenState();
}

class _ManageQuestionsScreenState extends State<ManageQuestionsScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() =>
        Provider.of<QuizProvider>(context, listen: false).loadQuestions(widget.roomId));
  }

  void _showQuestionForm([QuestionModel? question]) {
    final formKey = GlobalKey<FormState>();
    final qController = TextEditingController(text: question?.pertanyaan);
    final aController = TextEditingController(text: question?.pilihanA);
    final bController = TextEditingController(text: question?.pilihanB);
    final cController = TextEditingController(text: question?.pilihanC);
    final dController = TextEditingController(text: question?.pilihanD);
    final pointsController = TextEditingController(text: question?.poin.toString() ?? '10');
    String correctVal = question?.jawabanBenar.toUpperCase() ?? 'A';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            top: 24,
            left: 24,
            right: 24,
          ),
          child: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    question == null ? 'Tambah Soal Baru' : 'Edit Soal',
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: qController,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Pertanyaan',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) => v == null || v.isEmpty ? 'Pertanyaan wajib diisi' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: aController,
                    decoration: const InputDecoration(
                      labelText: 'Pilihan A',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) => v == null || v.isEmpty ? 'Pilihan A wajib diisi' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: bController,
                    decoration: const InputDecoration(
                      labelText: 'Pilihan B',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) => v == null || v.isEmpty ? 'Pilihan B wajib diisi' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: cController,
                    decoration: const InputDecoration(
                      labelText: 'Pilihan C',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) => v == null || v.isEmpty ? 'Pilihan C wajib diisi' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: dController,
                    decoration: const InputDecoration(
                      labelText: 'Pilihan D',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) => v == null || v.isEmpty ? 'Pilihan D wajib diisi' : null,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: correctVal,
                          decoration: const InputDecoration(
                            labelText: 'Jawaban Benar',
                            border: OutlineInputBorder(),
                          ),
                          items: ['A', 'B', 'C', 'D'].map((opt) {
                            return DropdownMenuItem(value: opt, child: Text('Pilihan $opt'));
                          }).toList(),
                          onChanged: (val) {
                            if (val != null) correctVal = val;
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: pointsController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Poin',
                            border: OutlineInputBorder(),
                          ),
                          validator: (v) {
                            if (v == null || v.isEmpty) return 'Poin wajib diisi';
                            if (int.tryParse(v) == null) return 'Harus angka';
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.indigo,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    onPressed: () async {
                      if (!formKey.currentState!.validate()) return;

                      final provider = Provider.of<QuizProvider>(context, listen: false);
                      bool success;

                      if (question == null) {
                        success = await provider.addQuestion(
                          roomId: widget.roomId,
                          pertanyaan: qController.text.trim(),
                          pilihanA: aController.text.trim(),
                          pilihanB: bController.text.trim(),
                          pilihanC: cController.text.trim(),
                          pilihanD: dController.text.trim(),
                          jawabanBenar: correctVal,
                          poin: int.parse(pointsController.text),
                        );
                      } else {
                        success = await provider.updateQuestion(
                          questionId: question.id,
                          roomId: widget.roomId,
                          pertanyaan: qController.text.trim(),
                          pilihanA: aController.text.trim(),
                          pilihanB: bController.text.trim(),
                          pilihanC: cController.text.trim(),
                          pilihanD: dController.text.trim(),
                          jawabanBenar: correctVal,
                          poin: int.parse(pointsController.text),
                        );
                      }

                      if (mounted) {
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(success ? 'Berhasil menyimpan soal' : 'Gagal menyimpan soal'),
                            backgroundColor: success ? Colors.green : Colors.red,
                          ),
                        );
                      }
                    },
                    child: const Text('Simpan Soal', style: TextStyle(color: Colors.white)),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Soal: ${widget.roomName}'),
        backgroundColor: Colors.amber.shade700,
        foregroundColor: Colors.white,
      ),
      body: Consumer<QuizProvider>(
        builder: (context, provider, child) {
          if (provider.questions.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.help_outline_rounded, size: 70, color: Colors.grey.shade400),
                    const SizedBox(height: 16),
                    const Text(
                      'Belum Ada Soal',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Mulai buat soal kuis dengan menekan tombol tambah di bawah.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: provider.questions.length,
            itemBuilder: (context, index) {
              final q = provider.questions[index];

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: ExpansionTile(
                  title: Text(
                    '${index + 1}. ${q.pertanyaan}',
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                  ),
                  subtitle: Text('Kunci: ${q.jawabanBenar} | Poin: ${q.poin}'),
                  childrenPadding: const EdgeInsets.all(16),
                  expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('A: ${q.pilihanA}'),
                    const SizedBox(height: 4),
                    Text('B: ${q.pilihanB}'),
                    const SizedBox(height: 4),
                    Text('C: ${q.pilihanC}'),
                    const SizedBox(height: 4),
                    Text('D: ${q.pilihanD}'),
                    const Divider(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton.icon(
                          icon: const Icon(Icons.edit, color: Colors.indigo),
                          label: const Text('Edit', style: TextStyle(color: Colors.indigo)),
                          onPressed: () => _showQuestionForm(q),
                        ),
                        const SizedBox(width: 8),
                        TextButton.icon(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          label: const Text('Hapus', style: TextStyle(color: Colors.red)),
                          onPressed: () async {
                            final confirm = await showDialog<bool>(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: const Text('Hapus Soal?'),
                                content: const Text('Soal ini akan dihapus dari kuis.'),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(context, false),
                                    child: const Text('Batal'),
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
                              await provider.deleteQuestion(q.id, widget.roomId);
                            }
                          },
                        ),
                      ],
                    )
                  ],
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.amber.shade700,
        foregroundColor: Colors.white,
        onPressed: () => _showQuestionForm(),
        child: const Icon(Icons.add),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16.0, 0, 16.0, 16.0),
          child: ElevatedButton.icon(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.check, color: Colors.white),
            label: const Text(
              'Selesai',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green.shade600,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

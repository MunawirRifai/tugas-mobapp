import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class CreateTemplateScreen extends StatefulWidget {
  const CreateTemplateScreen({super.key});

  @override
  State<CreateTemplateScreen> createState() => _CreateTemplateScreenState();
}

class _CreateTemplateScreenState extends State<CreateTemplateScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();

  String _selectedColorName = 'orange';
  String _selectedIconName = 'public';

  final List<Map<String, dynamic>> _questions = [
    {
      'pertanyaan': '',
      'pilihan_a': '',
      'pilihan_b': '',
      'pilihan_c': '',
      'pilihan_d': '',
      'jawaban_benar': 'A',
      'poin': 10,
    }
  ];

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

  bool _isLoading = false;

  void _addQuestion() {
    if (_questions.length >= 15) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Maksimal 15 pertanyaan per kuis.'), backgroundColor: Colors.orange),
      );
      return;
    }
    setState(() {
      _questions.add({
        'pertanyaan': '',
        'pilihan_a': '',
        'pilihan_b': '',
        'pilihan_c': '',
        'pilihan_d': '',
        'jawaban_benar': 'A',
        'poin': 10,
      });
    });
  }

  void _removeQuestion(int index) {
    if (_questions.length <= 1) return;
    setState(() {
      _questions.removeAt(index);
    });
  }

  Future<void> _saveTemplate() async {
    if (!_formKey.currentState!.validate()) return;

    final userId = Supabase.instance.client.auth.currentUser?.id;
    if (userId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Anda harus login terlebih dahulu.'), backgroundColor: Colors.red),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      await Supabase.instance.client.from('quiz_templates').insert({
        'creator_id': userId,
        'title': _titleController.text.trim(),
        'description': _descController.text.trim(),
        'icon_name': _selectedIconName,
        'color_name': _selectedColorName,
        'questions': _questions,
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Template kuis berhasil disimpan!'), backgroundColor: Colors.green),
        );
        Navigator.pop(context, true); // Return true to refresh parent
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menyimpan template: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeColor = _colors[_selectedColorName] ?? Colors.orange;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Buat Template Kuis'),
        backgroundColor: themeColor,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  // --- Section: General info ---
                  TextFormField(
                    controller: _titleController,
                    decoration: const InputDecoration(
                      labelText: 'Judul Kuis',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.title),
                    ),
                    validator: (v) => v == null || v.trim().isEmpty ? 'Judul kuis wajib diisi' : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _descController,
                    decoration: const InputDecoration(
                      labelText: 'Deskripsi Singkat',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.description_outlined),
                    ),
                    maxLines: 2,
                    validator: (v) => v == null || v.trim().isEmpty ? 'Deskripsi wajib diisi' : null,
                  ),
                  const SizedBox(height: 20),

                  // --- Section: Color Picker ---
                  const Text('Pilih Warna Tema:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: _colors.keys.map((name) {
                      final col = _colors[name]!;
                      final isSelected = _selectedColorName == name;
                      return GestureDetector(
                        onTap: () => setState(() => _selectedColorName = name),
                        child: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: col,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isSelected ? Colors.black87 : Colors.transparent,
                              width: 3,
                            ),
                          ),
                          child: isSelected
                              ? const Icon(Icons.check, color: Colors.white, size: 24)
                              : null,
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20),

                  // --- Section: Icon Picker ---
                  const Text('Pilih Ikon Kuis:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: _icons.keys.map((name) {
                      final iconData = _icons[name]!;
                      final isSelected = _selectedIconName == name;
                      return GestureDetector(
                        onTap: () => setState(() => _selectedIconName = name),
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: isSelected ? themeColor : Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelected ? themeColor : Colors.grey.shade300,
                              width: 2,
                            ),
                          ),
                          child: Icon(
                            iconData,
                            color: isSelected ? Colors.white : Colors.black87,
                            size: 28,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const Divider(height: 40),

                  // --- Section: Questions List ---
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Pertanyaan (${_questions.length})',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                      ),
                      TextButton.icon(
                        onPressed: _addQuestion,
                        icon: Icon(Icons.add, color: themeColor),
                        label: Text('Tambah', style: TextStyle(color: themeColor, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  ...List.generate(_questions.length, (qIdx) {
                    final q = _questions[qIdx];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 20),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      elevation: 3,
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Pertanyaan ke-${qIdx + 1}',
                                  style: TextStyle(fontWeight: FontWeight.bold, color: themeColor, fontSize: 15),
                                ),
                                if (_questions.length > 1)
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                                    onPressed: () => _removeQuestion(qIdx),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            TextFormField(
                              initialValue: q['pertanyaan'],
                              decoration: const InputDecoration(
                                labelText: 'Pertanyaan',
                                border: OutlineInputBorder(),
                              ),
                              maxLines: 2,
                              onChanged: (v) => q['pertanyaan'] = v.trim(),
                              validator: (v) => v == null || v.isEmpty ? 'Pertanyaan wajib diisi' : null,
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              initialValue: q['pilihan_a'],
                              decoration: const InputDecoration(
                                labelText: 'Pilihan A',
                                border: OutlineInputBorder(),
                              ),
                              onChanged: (v) => q['pilihan_a'] = v.trim(),
                              validator: (v) => v == null || v.isEmpty ? 'Pilihan A wajib diisi' : null,
                            ),
                            const SizedBox(height: 10),
                            TextFormField(
                              initialValue: q['pilihan_b'],
                              decoration: const InputDecoration(
                                labelText: 'Pilihan B',
                                border: OutlineInputBorder(),
                              ),
                              onChanged: (v) => q['pilihan_b'] = v.trim(),
                              validator: (v) => v == null || v.isEmpty ? 'Pilihan B wajib diisi' : null,
                            ),
                            const SizedBox(height: 10),
                            TextFormField(
                              initialValue: q['pilihan_c'],
                              decoration: const InputDecoration(
                                labelText: 'Pilihan C',
                                border: OutlineInputBorder(),
                              ),
                              onChanged: (v) => q['pilihan_c'] = v.trim(),
                              validator: (v) => v == null || v.isEmpty ? 'Pilihan C wajib diisi' : null,
                            ),
                            const SizedBox(height: 10),
                            TextFormField(
                              initialValue: q['pilihan_d'],
                              decoration: const InputDecoration(
                                labelText: 'Pilihan D',
                                border: OutlineInputBorder(),
                              ),
                              onChanged: (v) => q['pilihan_d'] = v.trim(),
                              validator: (v) => v == null || v.isEmpty ? 'Pilihan D wajib diisi' : null,
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: DropdownButtonFormField<String>(
                                    value: q['jawaban_benar'],
                                    decoration: const InputDecoration(
                                      labelText: 'Kunci Jawaban',
                                      border: OutlineInputBorder(),
                                    ),
                                    items: ['A', 'B', 'C', 'D'].map((letter) {
                                      return DropdownMenuItem(value: letter, child: Text('Pilihan $letter'));
                                    }).toList(),
                                    onChanged: (v) {
                                      if (v != null) {
                                        setState(() {
                                          q['jawaban_benar'] = v;
                                        });
                                      }
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  }),

                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: _saveTemplate,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green.shade600,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      elevation: 3,
                    ),
                    child: const Text(
                      'Simpan Template Kuis',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                  ),
                  const SizedBox(height: 30),
                ],
              ),
            ),
    );
  }
}

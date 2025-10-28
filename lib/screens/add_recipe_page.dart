import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

class AddRecipePage extends StatefulWidget {
  const AddRecipePage({super.key});

  @override
  State<AddRecipePage> createState() => _AddRecipePageState();
}

class _AddRecipePageState extends State<AddRecipePage> {
  final ImagePicker _picker = ImagePicker();
  File? _pickedImage;
  int _step = 1;

  final _nameCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _ingredientsCtrl = TextEditingController();
  final _stepsCtrl = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _submitting = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    _ingredientsCtrl.dispose();
    _stepsCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickFromGallery() async {
    final XFile? xf = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    if (xf == null) return;
    final saved = await _saveToAppDir(File(xf.path));
    setState(() {
      _pickedImage = saved;
      _step = 2;
    });
  }

  Future<void> _takePhoto() async {
    if (!(Platform.isAndroid || Platform.isIOS)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Camera tidak tersedia pada platform ini'),
        ),
      );
      return;
    }
    try {
      final XFile? xf = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 80,
      );
      if (xf == null) return;
      final saved = await _saveToAppDir(File(xf.path));
      if (!mounted) return;
      setState(() {
        _pickedImage = saved;
        _step = 2;
      });
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal membuka kamera: $e')));
    }
  }

  Future<File> _saveToAppDir(File src) async {
    final dir = await getApplicationDocumentsDirectory();
    final images = Directory('${dir.path}/images');
    if (!await images.exists()) await images.create(recursive: true);
    final ext = src.path.split('.').last;
    final name = '${const Uuid().v4()}.$ext';
    final dest = File('${images.path}/$name');
    return src.copy(dest.path);
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _submitting = true);

    final recipe = {
      'id': const Uuid().v4(),
      'judul': _nameCtrl.text.trim(),
      'deskripsi': _descCtrl.text.trim(),
      'bahan': _ingredientsCtrl.text
          .split(',')
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList(),
      'langkah': _stepsCtrl.text
          .split('\n')
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList(),
      'gambar': _pickedImage != null ? 'file://${_pickedImage!.path}' : '',
      'likes': 0,
    };

    // Save to app-local recipes file
    try {
      final dir = await getApplicationDocumentsDirectory();
      final localFile = File('${dir.path}/recipes_local.json');
      List<dynamic> arr = [];
      if (await localFile.exists()) {
        try {
          arr = json.decode(await localFile.readAsString()) as List<dynamic>;
        } catch (_) {
          arr = [];
        }
      }
      arr.add(recipe);
      await localFile.writeAsString(json.encode(arr));
    } catch (e) {
      if (kDebugMode) print('Failed to write local recipes: $e');
    }

    // Developer convenience: copy image into project's assets and append to lib/data/recipes.json when possible
    try {
      final projPub = File('${Directory.current.path}/pubspec.yaml');
      if (await projPub.exists()) {
        if (_pickedImage != null) {
          final assetsDir = Directory(
            '${Directory.current.path}/assets/images',
          );
          if (!await assetsDir.exists())
            await assetsDir.create(recursive: true);
          final ext = _pickedImage!.path.split('.').last;
          final destName = '${const Uuid().v4()}.$ext';
          final destFile = File('${assetsDir.path}/$destName');
          await _pickedImage!.copy(destFile.path);
          recipe['gambar'] = 'assets/images/$destName';
        }

        final recipesFile = File(
          '${Directory.current.path}/lib/data/recipes.json',
        );
        List<dynamic> list = [];
        if (await recipesFile.exists()) {
          try {
            list =
                json.decode(await recipesFile.readAsString()) as List<dynamic>;
          } catch (_) {
            list = [];
          }
        }
        list.add(recipe);
        await recipesFile.writeAsString(
          JsonEncoder.withIndent('  ').convert(list),
        );

        final pub = await projPub.readAsString();
        if (!pub.contains('assets/images/')) {
          final newPub = pub + '\nflutter:\n  assets:\n    - assets/images/\n';
          await projPub.writeAsString(newPub);
        }
      }
    } catch (e) {
      if (kDebugMode) print('Failed to update project files: $e');
    }

    if (!mounted) return;
    setState(() {
      _submitting = false;
      _step = 3;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _step == 1
              ? 'Unggah Foto'
              : _step == 2
              ? 'Detail Resep'
              : 'Selesai',
        ),
        leading: _step == 2
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => setState(() => _step = 1),
              )
            : null,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: _buildStep(context),
        ),
      ),
    );
  }

  Widget _buildStep(BuildContext context) {
    switch (_step) {
      case 1:
        return Column(
          children: [
            const SizedBox(height: 12),
            Text(
              'Unggah foto dan bagikan resep kreasi masakanmu disini!',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: const Color(0xFF7C2531),
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 24),
            Expanded(
              child: Center(
                child: GestureDetector(
                  onTap: _pickFromGallery,
                  child: Container(
                    width: 260,
                    height: 260,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFC4C4C4)),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.add, size: 36, color: Colors.grey[400]),
                        const SizedBox(height: 8),
                        Text(
                          'Unggah Foto',
                          style: TextStyle(color: Colors.grey[400]),
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: _takePhoto,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF7C2531),
                          ),
                          child: const Text('Buka Kamera'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        );

      case 2:
        return Column(
          children: [
            if (_pickedImage != null)
              Container(
                width: double.infinity,
                height: 220,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  image: DecorationImage(
                    image: FileImage(_pickedImage!),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            const SizedBox(height: 12),
            Expanded(
              child: Form(
                key: _formKey,
                child: ListView(
                  children: [
                    TextFormField(
                      controller: _nameCtrl,
                      decoration: InputDecoration(
                        labelText: 'Nama masakan',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      validator: (v) => (v == null || v.isEmpty)
                          ? 'Nama masakan wajib diisi'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _descCtrl,
                      maxLines: 4,
                      decoration: InputDecoration(
                        labelText: 'Deskripsi / ringkasan',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _ingredientsCtrl,
                      decoration: InputDecoration(
                        labelText: 'Bahan (pisahkan dengan koma)',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _stepsCtrl,
                      maxLines: 6,
                      decoration: InputDecoration(
                        labelText:
                            'Langkah-langkah (baris baru = langkah baru)',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: _submitting ? null : _submit,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF7C2531),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: _submitting
                            ? const CircularProgressIndicator(
                                color: Colors.white,
                              )
                            : const Text('Simpan'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );

      case 3:
        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.check_circle_outline,
              size: 88,
              color: Color(0xFF7C2531),
            ),
            const SizedBox(height: 16),
            const Text(
              'Berhasil!',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Resep telah tersimpan. Anda dapat melihatnya di halaman utama.',
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () =>
                    Navigator.of(context).popUntil((r) => r.isFirst),
                style: OutlinedButton.styleFrom(
                  backgroundColor: const Color(0xFFEFEFEF),
                ),
                child: const Text(
                  'Kembali ke beranda',
                  style: TextStyle(color: Color(0xFF7C2531)),
                ),
              ),
            ),
          ],
        );

      default:
        return const SizedBox.shrink();
    }
  }
}

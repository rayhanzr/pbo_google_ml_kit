import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:google_ml_kit/google_ml_kit.dart';
import 'package:image_picker/image_picker.dart';

void main() => runApp(const PboMlApp());

class PboMlApp extends StatelessWidget {
  const PboMlApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'PBO Google ML Kit',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: const MlPboPage(),
    );
  }
}

class MlImage {
  final String path;
  final String sourceName;

  const MlImage({required this.path, required this.sourceName});
}

abstract class MlProcessor {
  Future<MlAnalysisResult> process(MlImage image);
  String get processorName;
}

class MlAnalysisResult {
  final String text;
  final DateTime analyzedAt;

  MlAnalysisResult({required this.text, required this.analyzedAt});

  bool get isEmpty => text.trim().isEmpty;
}

class MlProcessingException implements Exception {
  final String message;
  const MlProcessingException(this.message);

  @override
  String toString() => message;
}

abstract class MlProcessorBase implements MlProcessor {}

class TextProcessor extends MlProcessorBase {
  @override
  String get processorName => 'Google ML Kit Text Recognition';

  @override
  Future<MlAnalysisResult> process(MlImage image) async {
    if (image.path.isEmpty) {
      throw const MlProcessingException('Path gambar tidak boleh kosong.');
    }

    final recognizer = GoogleMlKit.vision.textRecognizer();
    try {
      final recognized = await recognizer.processImage(
        InputImage.fromFilePath(image.path),
      );
      return MlAnalysisResult(
        text: recognized.text,
        analyzedAt: DateTime.now(),
      );
    } catch (error) {
      throw MlProcessingException('Gagal memproses gambar: $error');
    } finally {
      await recognizer.close();
    }
  }
}

class AnalysisService {
  final MlProcessor processor;
  final List<MlAnalysisResult> history = [];

  AnalysisService(this.processor);

  Future<MlAnalysisResult> analyze(MlImage image) async {
    final result = await processor.process(image);
    history.add(result);
    return result;
  }
}

class MlPboPage extends StatefulWidget {
  const MlPboPage({super.key});

  @override
  State<MlPboPage> createState() => _MlPboPageState();
}

class _MlPboPageState extends State<MlPboPage> {
  final ImagePicker _picker = ImagePicker();
  final AnalysisService _service = AnalysisService(TextProcessor());

  MlImage? _image;
  MlAnalysisResult? _result;
  String? _error;
  bool _loading = false;

  Future<void> _pickAndAnalyze(ImageSource source) async {
    setState(() {
      _error = null;
      _result = null;
    });

    try {
      final file = await _picker.pickImage(
        source: source,
        imageQuality: 85,
        maxWidth: 1600,
      );
      if (file == null) return;

      setState(() {
        _image = MlImage(path: file.path, sourceName: source.name);
        _loading = true;
      });

      final result = await _service.analyze(_image!);
      setState(() {
        _result = result;
        _loading = false;
      });
    } on MlProcessingException catch (error) {
      setState(() {
        _error = error.message;
        _loading = false;
      });
    } catch (error) {
      setState(() {
        _error = 'Terjadi kesalahan: $error';
        _loading = false;
      });
    }
  }

  void _openImagePreview() {
    final imagePath = _image?.path;
    if (imagePath == null) return;

    showDialog<void>(
      context: context,
      builder: (dialogContext) => Dialog.fullscreen(
        backgroundColor: Colors.black,
        child: Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(
            backgroundColor: Colors.black,
            foregroundColor: Colors.white,
            title: const Text('Pratinjau Foto'),
            leading: IconButton(
              icon: const Icon(Icons.close),
              onPressed: () => Navigator.of(dialogContext).pop(),
            ),
          ),
          body: InteractiveViewer(
            minScale: 0.5,
            maxScale: 4,
            child: Center(
              child: Image.file(File(imagePath), fit: BoxFit.contain),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('PBO Google ML Kit'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Text Recognition',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 12),
                  if (_image != null)
                    Tooltip(
                      message: 'Ketuk untuk melihat foto lebih besar',
                      child: Semantics(
                        button: true,
                        label: 'Buka pratinjau foto',
                        child: GestureDetector(
                          onTap: _openImagePreview,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Stack(
                              alignment: Alignment.bottomCenter,
                              children: [
                                Image.file(
                                  File(_image!.path),
                                  height: 220,
                                  width: double.infinity,
                                  fit: BoxFit.contain,
                                ),
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 8,
                                  ),
                                  color: Colors.black54,
                                  child: const Text(
                                    'Ketuk untuk melihat lebih besar',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(color: Colors.white),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  if (_loading) ...[
                    const SizedBox(height: 16),
                    const LinearProgressIndicator(),
                  ],
                  if (_error != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Text(
                        _error!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ),
                  if (_result != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _result!.isEmpty
                                ? 'Tidak ada teks terdeteksi.'
                                : _result!.text,
                            style: Theme.of(context).textTheme.bodyLarge,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Riwayat dalam service: ${_service.history.length}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: _loading
                              ? null
                              : () => _pickAndAnalyze(ImageSource.camera),
                          icon: const Icon(Icons.photo_camera),
                          label: const Text('Kamera'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton.tonalIcon(
                          onPressed: _loading
                              ? null
                              : () => _pickAndAnalyze(ImageSource.gallery),
                          icon: const Icon(Icons.photo_library),
                          label: const Text('Galeri'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

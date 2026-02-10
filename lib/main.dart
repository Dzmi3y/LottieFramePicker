import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:file_picker/file_picker.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.blue),
      home: const LottieFilePlayer(),
    );
  }
}

class LottieFilePlayer extends StatefulWidget {
  const LottieFilePlayer({super.key});

  @override
  State<LottieFilePlayer> createState() => _LottieFilePlayerState();
}

class _LottieFilePlayerState extends State<LottieFilePlayer> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  LottieComposition? _composition;
  Uint8List? _selectedFileBytes;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this);
    _controller.addListener(() => setState(() {}));
  }

  Future<void> _pickLottieFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['json'],
    );

    if (result != null && result.files.first.bytes != null) {
      setState(() {
        _selectedFileBytes = result.files.first.bytes;
      });
    } else if (result != null && result.files.first.path != null) {
      final file = File(result.files.first.path!);
      final bytes = await file.readAsBytes();
      setState(() {
        _selectedFileBytes = bytes;
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lottie Player'),
        actions: [
          IconButton(
            icon: const Icon(Icons.file_open),
            onPressed: _pickLottieFile,
            tooltip: "Load JSON",
          )
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Center(
              child: _selectedFileBytes == null
                  ? const Text("Tap the folder icon to load a Lottie JSON")
                  : Lottie.memory(
                      _selectedFileBytes!,
                      controller: _controller,
                      onLoaded: (composition) {
                        _composition = composition;
                        _controller.duration = composition.duration;
                        _controller.forward();
                      },
                    ),
            ),
          ),
          if (_selectedFileBytes != null) _buildControls(),
        ],
      ),
    );
  }

  Widget _buildControls() {
  final int totalFrames = _composition?.durationFrames.toInt() ?? 0;
  final int currentFrame = (_controller.value * totalFrames).toInt();

  return Card(
    margin: const EdgeInsets.all(20),
    child: Padding(
      padding: const EdgeInsets.all(15),
      child: Column(
        children: [
          Text(
            "Frame: $currentFrame / $totalFrames",
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          
          Slider(
            value: _controller.value,
            divisions: totalFrames > 0 ? totalFrames : null, 
            onChanged: (v) {
              setState(() {
                _controller.value = v;
              });
            },
          ),
          
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.skip_previous),
                onPressed: () => _controller.value = 0,
              ),
              const SizedBox(width: 10),
              ElevatedButton.icon(
                onPressed: () {
                  setState(() {
                    _controller.isAnimating ? _controller.stop() : _controller.repeat();
                  });
                },
                icon: Icon(_controller.isAnimating ? Icons.pause : Icons.play_arrow),
                label: Text(_controller.isAnimating ? "Pause" : "Play"),
              ),
              const SizedBox(width: 10),
              IconButton(
                icon: const Icon(Icons.skip_next),
                onPressed: () => _controller.value = 1.0,
              ),
            ],
          ),
        ],
      ),
    ),
  );
}
}

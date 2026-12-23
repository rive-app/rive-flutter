import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:rive/rive.dart' as rive;

/// The Android backend to initialize Rive with, so one build can compare
/// OpenGL ES and Vulkan, including on a device farm where nothing can be
/// passed in. Taken from [requested] (`opengl` or `vulkan`, e.g. a deep link
/// or `--dart-define=RIVE_ANDROID_BACKEND=vulkan`) when set; otherwise
/// Android asks on launch. The backend is fixed for the process by
/// [rive.RiveNative.init], so it cannot change later.
Future<rive.RiveAndroidRenderBackend> chooseAndroidBackend(
    String requested) async {
  if (requested.isNotEmpty) {
    return requested == 'vulkan'
        ? rive.RiveAndroidRenderBackend.vulkan
        : rive.RiveAndroidRenderBackend.opengl;
  }
  if (kIsWeb || !Platform.isAndroid) {
    return rive.RiveAndroidRenderBackend.opengl;
  }
  final chosen = Completer<rive.RiveAndroidRenderBackend>();
  runApp(_BackendPicker(onChosen: (backend) {
    // A second tap before the app switches must not complete it again.
    if (!chosen.isCompleted) {
      chosen.complete(backend);
    }
  }));
  return chosen.future;
}

class _BackendPicker extends StatelessWidget {
  const _BackendPicker({required this.onChosen});

  final void Function(rive.RiveAndroidRenderBackend) onChosen;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      themeMode: ThemeMode.dark,
      darkTheme: ThemeData(brightness: Brightness.dark),
      home: Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Android render backend',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text('Fixed until the app restarts.'),
              const SizedBox(height: 32),
              for (final (backend, label) in const [
                (rive.RiveAndroidRenderBackend.opengl, 'OpenGL ES'),
                (rive.RiveAndroidRenderBackend.vulkan, 'Vulkan'),
              ])
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: SizedBox(
                    width: 260,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: () => onChosen(backend),
                      child: Text(label, style: const TextStyle(fontSize: 18)),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

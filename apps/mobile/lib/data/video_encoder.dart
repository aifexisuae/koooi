import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Turns drawn frames into a video file with the phone's own encoder.
abstract class VideoEncoder {
  Future<void> start({
    required String path,
    required int width,
    required int height,
    required int fps,
  });

  /// One frame of raw RGBA pixels.
  Future<void> add(Uint8List rgba);
  Future<void> finish();
  Future<void> cancel();
}

/// AVAssetWriter on iOS (AppDelegate.swift), MediaCodec on Android
/// (VideoFileWriter.kt).
class PhoneVideoEncoder implements VideoEncoder {
  static const _channel = MethodChannel('koooi/video');

  @override
  Future<void> start({
    required String path,
    required int width,
    required int height,
    required int fps,
  }) => _channel.invokeMethod<void>('start', {
    'path': path,
    'width': width,
    'height': height,
    'fps': fps,
    'bitrate': 8000000,
  });

  @override
  Future<void> add(Uint8List rgba) => _channel.invokeMethod('frame', rgba);
  @override
  Future<void> finish() => _channel.invokeMethod('finish');
  @override
  Future<void> cancel() => _channel.invokeMethod('cancel');
}

final videoEncoderProvider = Provider<VideoEncoder>(
  (ref) => PhoneVideoEncoder(),
);

/// Draws [seconds] of video with [paint] and writes it to [path]. Returns
/// false when [cancelled]; the unfinished file is removed then, and when
/// anything fails.
Future<bool> renderVideo({
  required VideoEncoder encoder,
  required String path,
  required int seconds,
  required ui.Size size,
  required void Function(ui.Canvas canvas, ui.Size size, double t) paint,
  required void Function(double progress) onProgress,
  required bool Function() cancelled,

  /// Completes once the app is on screen: a phone can't draw in the
  /// background.
  required Future<void> Function() onScreen,
  int fps = 30,
}) async {
  final width = size.width.round(), height = size.height.round();
  final frames = seconds * fps;
  var done = false;
  try {
    await encoder.start(path: path, width: width, height: height, fps: fps);
    for (var i = 0; i < frames; i++) {
      await onScreen();
      if (cancelled()) return false;
      final rec = ui.PictureRecorder();
      paint(ui.Canvas(rec), size, i / fps);
      final picture = rec.endRecording();
      final image = await picture.toImage(width, height);
      picture.dispose();
      final data = await image.toByteData();
      image.dispose();
      if (data == null) throw StateError('no frame');
      await encoder.add(data.buffer.asUint8List());
      onProgress((i + 1) / frames);
    }
    await encoder.finish();
    done = true;
    return true;
  } finally {
    if (!done) {
      try {
        await encoder.cancel();
      } on Exception {
        // The first problem is the one to report.
      }
      final f = File(path);
      if (f.existsSync()) f.deleteSync();
    }
  }
}

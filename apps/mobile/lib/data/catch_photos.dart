import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

import 'catch_sync.dart' show newClientUuid;

enum PhotoSource { camera, gallery }

/// Opens the camera or gallery and keeps a private copy of the photo in the
/// app's own folder. Returns its path, or null when the angler cancels.
typedef CatchPhotoPicker = Future<String?> Function(PhotoSource source);

final catchPhotoPickerProvider = Provider<CatchPhotoPicker>(
  (ref) => pickCatchPhoto,
);

String? _photoDir;

/// Finds the photo folder once at start, for [photoFile].
Future<void> initPhotoFolder() async {
  final base = await getApplicationSupportDirectory();
  _photoDir = '${base.path}/catch_photos';
}

/// The file behind a saved photo path. iOS can move the app's folder when the
/// app is updated, so a path saved earlier may point to the old place; the
/// photo itself moved along and keeps its name.
File photoFile(String path, {String? folder}) {
  final saved = File(path);
  final dir = folder ?? _photoDir;
  if (dir == null || saved.existsSync()) return saved;
  final moved = File('$dir/${path.split('/').last}');
  return moved.existsSync() ? moved : saved;
}

Future<String?> pickCatchPhoto(PhotoSource source) async {
  final picked = await ImagePicker().pickImage(
    source: source == PhotoSource.camera
        ? ImageSource.camera
        : ImageSource.gallery,
    // Large enough for fish ID and a measuring board; small enough for a
    // weak signal by the water. Re-encoding also writes JPEG on iOS.
    maxWidth: 2560,
    maxHeight: 2560,
    imageQuality: 85,
    requestFullMetadata: false,
  );
  if (picked == null) return null;
  final base = await getApplicationSupportDirectory();
  final dir = Directory('${base.path}/catch_photos');
  await dir.create(recursive: true);
  final dot = picked.name.lastIndexOf('.');
  final ext = dot < 0 ? '.jpg' : picked.name.substring(dot).toLowerCase();
  final dest = '${dir.path}/${newClientUuid()}$ext';
  await picked.saveTo(dest);
  return dest;
}

/// Removes the phone's copy (after the angler deletes the catch).
Future<void> deleteCatchPhoto(String? path) async {
  if (path == null) return;
  try {
    final f = photoFile(path);
    if (await f.exists()) await f.delete();
  } on FileSystemException {
    // Already gone.
  }
}

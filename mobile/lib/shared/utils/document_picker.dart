import 'dart:io';

import 'package:file_picker/file_picker.dart';

import 'file_utils.dart';
import 'image_compression.dart';

typedef DocumentPicker = Future<AttachedFile?> Function();

/// Lets the user pick one JPG, PNG or PDF. Images are shrunk first; a file that
/// is still over the upload limit throws [FileTooLargeError].
Future<AttachedFile?> pickDocument() async {
  final result = await FilePicker.platform.pickFiles(
    type: FileType.custom,
    allowedExtensions: const ['jpg', 'jpeg', 'png', 'pdf'],
  );
  final path = result?.files.single.path;
  if (path == null) return null;
  final file = await compressForUpload(File(path));
  return prepareAnyFile(file.path, file.path == path ? result!.files.single.name : file.uri.pathSegments.last);
}

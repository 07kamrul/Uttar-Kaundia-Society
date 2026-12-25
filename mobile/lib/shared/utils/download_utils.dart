import 'dart:io';

import 'package:dio/dio.dart' as dio;
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';

import '../../core/network/api_client.dart';

Directory _downloadsIn(Directory parent) => Directory('${parent.path}/downloads');

/// Removes every file saved by [saveDownload], and those that earlier versions
/// kept in the documents folder.
Future<void> clearDownloads() async {
  for (final parent in [await getTemporaryDirectory(), await getApplicationDocumentsDirectory()]) {
    final downloads = _downloadsIn(parent);
    if (downloads.existsSync()) await downloads.delete(recursive: true);
  }
}

/// Saves [bytes] in temporary storage, which is in no backup and is emptied at
/// sign-out ([clearDownloads]), and returns the file.
Future<File> saveDownload(List<int> bytes, String fileName) async {
  final downloads = _downloadsIn(await getTemporaryDirectory());
  if (!downloads.existsSync()) downloads.createSync(recursive: true);
  final safeName = fileName.replaceAll(RegExp(r'[\\/:*?"<>|]'), '-');
  final file = File('${downloads.path}/$safeName');
  await file.writeAsBytes(bytes);
  return file;
}

/// Saves downloaded bytes and opens them; injectable so tests skip the disk.
typedef FileOpener = Future<void> Function(List<int> bytes, String fileName);

Future<void> saveAndOpenFile(List<int> bytes, String fileName) async {
  final file = await saveDownload(bytes, fileName);
  await OpenFilex.open(file.path);
}

/// First bytes of the kinds of file the app accepts as attachments.
const _signatures = <String, List<int>>{
  '.pdf': [0x25, 0x50, 0x44, 0x46],
  '.jpg': [0xFF, 0xD8, 0xFF],
  '.png': [0x89, 0x50, 0x4E, 0x47],
};

/// `.pdf`, `.jpg` or `.png` by content, for downloads that come without a file
/// name; empty when it is none of them.
String fileExtensionOf(List<int> bytes) {
  for (final MapEntry(key: extension, value: signature) in _signatures.entries) {
    if (bytes.length < signature.length) continue;
    if (Iterable<int>.generate(signature.length).every((i) => bytes[i] == signature[i])) return extension;
  }
  return '';
}

/// Downloads via [api] (Bearer-authenticated) then opens with open_filex.
/// Used for PDFs and other non-inline attachments.
Future<void> downloadAndOpen({
  required ApiClient api,
  required String path,
  required String fileName,
  Map<String, dynamic>? query,
}) async {
  final bytes = await api.downloadBytes(path, query: query);
  final file = await saveDownload(bytes, fileName);
  await OpenFilex.open(file.path);
}

/// Opens an absolute URL by downloading through dio (no auth header needed
/// for static uploads) then open_filex.
Future<void> downloadUrlAndOpen({
  required dio.Dio dioClient,
  required String url,
  required String fileName,
}) async {
  final res = await dioClient.get<List<int>>(
    url,
    options: dio.Options(responseType: dio.ResponseType.bytes),
  );
  final file = await saveDownload(res.data ?? const [], fileName);
  await OpenFilex.open(file.path);
}

import 'package:mime/mime.dart';

import '../../../shared/utils/download_utils.dart';
import '../data/membership_repository.dart';
import '../domain/membership_entities.dart';
import 'list_form_cubit.dart';
import 'membership_cubit.dart' show optionalLoad;

/// Null lists failed to load; the panel offers a retry instead of "none".
class MyData {
  const MyData({required this.documents, required this.corrections});

  final List<MyDocument>? documents;
  final List<DataCorrection>? corrections;
}

/// The longest file signature the MIME lookup needs.
const _signatureBytes = 16;

const _extensions = {
  'image/jpeg': '.jpg',
  'image/png': '.png',
  'image/webp': '.webp',
  'image/gif': '.gif',
  'application/pdf': '.pdf',
};

/// [name] with the extension of its content, so the phone can open the file.
String withExtension(String name, List<int> bytes) {
  final extension = _extensions[lookupMimeType('', headerBytes: bytes.take(_signatureBytes).toList())];
  if (extension == null || name.toLowerCase().endsWith(extension)) return name;
  return '$name$extension';
}

/// The member's own papers and data-correction requests (profile page).
class MyDataCubit extends ListFormCubit<MyData> {
  MyDataCubit(this._repo, {FileOpener openFile = saveAndOpenFile}) : _openFile = openFile;

  final MembershipRepository _repo;
  final FileOpener _openFile;

  @override
  Future<MyData> fetch() async {
    final documents = optionalLoad(_repo.documents);
    final corrections = optionalLoad(_repo.corrections);
    return MyData(documents: await documents, corrections: await corrections);
  }

  /// False when the paper could not be downloaded, stored or opened.
  Future<bool> open(MyDocument document) async {
    try {
      final bytes = await _repo.downloadDocument(document);
      await _openFile(bytes, withExtension(document.label, bytes));
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> requestCorrection({required String field, required String value, required String reason}) =>
      run(() => _repo.requestCorrection(field: field, value: value, reason: reason));
}

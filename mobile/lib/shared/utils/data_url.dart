import 'dart:typed_data';

/// Bytes of an inline image (`data:image/png;base64,…`), or null when [value]
/// is not one.
Uint8List? imageDataUrlBytes(String? value) {
  if (value == null || !value.startsWith('data:image')) return null;
  try {
    return UriData.parse(value).contentAsBytes();
  } on FormatException {
    return null;
  }
}

import 'package:flutter_test/flutter_test.dart';
import 'package:kaundia_app/shared/utils/download_utils.dart';

void main() {
  test('fileExtensionOf tells the attachment kinds apart by content', () {
    expect(fileExtensionOf([0x25, 0x50, 0x44, 0x46, 0x2D]), '.pdf');
    expect(fileExtensionOf([0xFF, 0xD8, 0xFF, 0xE0]), '.jpg');
    expect(fileExtensionOf([0x89, 0x50, 0x4E, 0x47]), '.png');
    expect(fileExtensionOf([1, 2, 3, 4]), '');
    expect(fileExtensionOf([]), '');
  });
}

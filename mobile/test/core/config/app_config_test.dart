import 'package:flutter_test/flutter_test.dart';
import 'package:kaundia_app/core/config/app_config.dart';

void main() {
  group('fileUrl', () {
    // The server stores `photos/member_7/x.jpg` and serves it under /uploads.
    test('serves a stored path from /uploads', () {
      expect(
        AppConfig.fileUrl('documents/member_7/nid.pdf'),
        '${AppConfig.uploadsBaseUrl}/uploads/documents/member_7/nid.pdf',
      );
    });

    test('does not repeat a prefix that is already there', () {
      final expected = '${AppConfig.uploadsBaseUrl}/uploads/photos/p.jpg';
      expect(AppConfig.fileUrl('/uploads/photos/p.jpg'), expected);
      expect(AppConfig.fileUrl('uploads/photos/p.jpg'), expected);
    });

    test('a folder that only starts with "uploads" still gets the prefix', () {
      expect(AppConfig.fileUrl('uploads_old/p.jpg'), '${AppConfig.uploadsBaseUrl}/uploads/uploads_old/p.jpg');
    });
  });
}

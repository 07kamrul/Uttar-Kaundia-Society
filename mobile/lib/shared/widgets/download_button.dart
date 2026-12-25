import 'package:flutter/material.dart';

import '../utils/download_utils.dart';
import 'widgets.dart';

/// A button that fetches a file with [fetch] and hands it to [openFile] under
/// [fileName]. It shows a spinner while loading and [failedMessage] when the
/// download fails (never the server's own text).
class DownloadButton extends StatefulWidget {
  const DownloadButton({
    super.key,
    required this.label,
    required this.fetch,
    required this.fileName,
    required this.failedMessage,
    this.openFile = saveAndOpenFile,
    this.variant = AppButtonVariant.secondary,
    this.icon = Icons.download_outlined,
  });

  final String label;
  final Future<List<int>> Function() fetch;
  final String fileName;
  final String failedMessage;
  final FileOpener openFile;
  final AppButtonVariant variant;
  final IconData icon;

  @override
  State<DownloadButton> createState() => _DownloadButtonState();
}

class _DownloadButtonState extends State<DownloadButton> {
  bool _loading = false;

  Future<void> _download() async {
    setState(() => _loading = true);
    try {
      await widget.openFile(await widget.fetch(), widget.fileName);
    } on Exception {
      if (mounted) showAppToast(context, widget.failedMessage, error: true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) => AppButton(
        label: widget.label,
        icon: widget.icon,
        variant: widget.variant,
        loading: _loading,
        onPressed: _download,
      );
}

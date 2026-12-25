import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/attachment_viewer.dart';
import '../../../../shared/widgets/tap_to_load_image.dart';
import '../../../../shared/widgets/widgets.dart';
import 'management_widgets.dart';

const _minZoom = 1.0;
const _maxZoom = 3.0;
const _zoomStep = 0.5;
const _stageHeight = 260.0;

/// The proof a member sent: images can be zoomed and turned in place, other
/// files are opened from here.
class VerificationProof extends StatefulWidget {
  const VerificationProof({super.key, required this.url});

  final String? url;

  @override
  State<VerificationProof> createState() => _VerificationProofState();
}

class _VerificationProofState extends State<VerificationProof> {
  double _zoom = _minZoom;
  int _turns = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final url = widget.url;
    if (url == null) {
      return ManagementCallout(message: l10n.adminPaymentVerificationsDrawerNoProof, icon: Icons.receipt_outlined);
    }
    final isImage = attachmentKindFor(url) == AttachmentKind.image;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (isImage)
          _stage(context, url)
        else
          ManagementCallout(message: l10n.attachmentViewerPreviewUnavailable, icon: Icons.receipt_outlined),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (isImage) ..._tools(l10n),
            AppButton(
              key: const Key('proofOpen'),
              label: l10n.adminPaymentVerificationsViewProof,
              icon: Icons.open_in_full,
              variant: AppButtonVariant.ghost,
              onPressed: () => showAttachmentViewer(
                context,
                rawPathOrUrl: url,
                title: l10n.adminPaymentVerificationsDrawerProof,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _stage(BuildContext context, String url) => Container(
        height: _stageHeight,
        clipBehavior: Clip.hardEdge,
        decoration: BoxDecoration(color: Theme.of(context).colorScheme.surfaceContainerHighest),
        child: TapToLoadImage(
          builder: () => InteractiveViewer(
            maxScale: _maxZoom,
            child: Transform.scale(
              scale: _zoom,
              child: RotatedBox(
                key: const Key('proofTurn'),
                quarterTurns: _turns,
                child: Image.network(
                  url,
                  fit: BoxFit.contain,
                  semanticLabel: AppLocalizations.of(context).adminPaymentVerificationsDrawerProofAlt,
                  errorBuilder: (context, _, __) => Center(
                    child: Text(
                      AppLocalizations.of(context).attachmentViewerMissing,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

  List<Widget> _tools(AppLocalizations l10n) => [
        IconButton(
          key: const Key('proofZoomIn'),
          tooltip: l10n.adminPaymentVerificationsDrawerZoomIn,
          icon: const Icon(Icons.zoom_in),
          onPressed: _zoom >= _maxZoom ? null : () => setState(() => _zoom += _zoomStep),
        ),
        IconButton(
          key: const Key('proofZoomOut'),
          tooltip: l10n.adminPaymentVerificationsDrawerZoomOut,
          icon: const Icon(Icons.zoom_out),
          onPressed: _zoom <= _minZoom ? null : () => setState(() => _zoom -= _zoomStep),
        ),
        IconButton(
          key: const Key('proofRotate'),
          tooltip: l10n.adminPaymentVerificationsDrawerRotate,
          icon: const Icon(Icons.rotate_right),
          onPressed: () => setState(() => _turns = (_turns + 1) % 4),
        ),
      ];
}

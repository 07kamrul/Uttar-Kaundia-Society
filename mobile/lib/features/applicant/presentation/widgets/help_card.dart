import 'package:flutter/material.dart';

import '../../../../core/di/injector.dart';
import '../../../../core/helpline/helpline_repository.dart';
import '../../../../core/phone/phone.dart' show telUri, whatsAppUri;
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/utils/external_link_launcher.dart';
import '../../../../shared/widgets/widgets.dart';

/// "Questions?" card with call / WhatsApp buttons once the society has set a
/// helpline number (Angular shared/help-card).
class HelpCard extends StatefulWidget {
  const HelpCard({
    super.key,
    required this.title,
    required this.body,
    this.repository,
    this.launcher = const UrlLauncherExternalLinkLauncher(),
  });

  final String title;
  final String body;
  final HelplineRepository? repository;
  final ExternalLinkLauncher launcher;

  @override
  State<HelpCard> createState() => _HelpCardState();
}

class _HelpCardState extends State<HelpCard> {
  late final Future<Helpline> _helpline = (widget.repository ?? sl<HelplineRepository>()).load();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppCard(
      title: widget.title,
      child: FutureBuilder<Helpline>(
        future: _helpline,
        builder: (context, snapshot) {
          final helpline = snapshot.data ?? Helpline.empty;
          final call = helpline.enabled ? telUri(helpline.phone) : null;
          final chat = helpline.enabled ? whatsAppUri(helpline.whatsapp) : null;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(widget.body),
              if (call != null || chat != null) const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (call != null)
                    AppButton(
                      label: l10n.helpCall,
                      icon: Icons.call_outlined,
                      variant: AppButtonVariant.secondary,
                      onPressed: () => widget.launcher.open(call),
                    ),
                  if (chat != null)
                    AppButton(
                      label: l10n.helpWhatsapp,
                      icon: Icons.chat_outlined,
                      variant: AppButtonVariant.secondary,
                      onPressed: () => widget.launcher.open(chat),
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

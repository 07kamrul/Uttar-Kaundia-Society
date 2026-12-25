import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injector.dart';
import '../../../../core/router/guards.dart' show applicantHome;
import '../../../../l10n/app_localizations.dart';
import '../../../member/data/member_repository.dart';
import '../../../member/pages/change_password_page.dart';
import '../widgets/back_to_application.dart';

/// `/application/change-password`: the member page with its own app bar, since
/// applicants have no member shell to navigate back with.
class ApplicantChangePasswordPage extends StatelessWidget {
  const ApplicantChangePasswordPage({super.key, this.repository});

  final MemberRepository? repository;

  @override
  Widget build(BuildContext context) {
    // A temporary password must be replaced first: there is no way back.
    final isForced = sl<SessionManager>().session?.mustChangePassword ?? false;
    return BackToApplication(
      enabled: !isForced,
      child: Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context).applicationStatusChangePassword),
        automaticallyImplyLeading: false,
        leading: isForced ? null : IconButton(
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go(applicantHome),
        ),
      ),
      body: ChangePasswordPage(repository: repository),
      ),
    );
  }
}

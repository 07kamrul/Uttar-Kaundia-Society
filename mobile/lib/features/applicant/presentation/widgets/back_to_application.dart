import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/guards.dart' show applicantHome;

/// The system back button leads to the status page instead of leaving the app:
/// applicant pages are not stacked on each other.
class BackToApplication extends StatelessWidget {
  const BackToApplication({super.key, required this.child, this.enabled = true});

  final Widget child;
  final bool enabled;

  @override
  Widget build(BuildContext context) => PopScope(
        canPop: !enabled,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) context.go(applicantHome);
        },
        child: child,
      );
}

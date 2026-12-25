import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'bloc/auth_bloc.dart';

/// Ends the session and shows the login page.
void signOut(BuildContext context) {
  context.read<AuthBloc>().add(const AuthLogoutRequested());
  context.go('/login');
}

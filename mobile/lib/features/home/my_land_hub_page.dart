import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../core/di/injector.dart';
import '../../core/navigation/nav_items.dart';
import '../../core/network/api_client.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/widgets.dart';
import '../member/data/member_repository.dart';
import '../member/presentation/widgets/member_ui.dart';
import 'hub_page.dart';
import 'hub_tile_texts.dart';
import 'my_land_cubit.dart';
import 'widgets/my_land_properties.dart';

const _newPropertyRoute = '/property-requests/new';

/// "আমার জমি": the member's own properties and papers, then neighbours and the
/// plot map. The new-property request is a button and gates the property list.
class MyLandHubPage extends StatelessWidget {
  const MyLandHubPage({super.key, this.can, this.repository});

  /// Defaults to the signed-in session; overridable for tests.
  final bool Function(String)? can;

  /// Injected in tests; defaults to the app ApiClient.
  final MemberRepository? repository;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final allowed = can ?? sl<SessionManager>().session?.can ?? (_) => false;
    final items = AppNav.hubItems(NavArea.land, can: allowed);
    final newProperty = items.where((i) => i.route == _newPropertyRoute).firstOrNull;
    final header = PageHeader(title: loc.navAreaLand, icon: Icons.landscape_outlined);
    final tiles = HubTileGrid(items: items.where((i) => i.route != _newPropertyRoute).toList());
    if (newProperty == null) return PageBody(children: [header, tiles]);
    return BlocProvider(
      create: (_) => MyLandCubit(repository ?? MemberRepository(apiClient: sl<ApiClient>()))..load(),
      child: Builder(
        builder: (context) => PageBody(
          onRefresh: context.read<MyLandCubit>().load,
          children: [
            header,
            Gutter(
              vertical: 8,
              child: AppButton(
                key: const Key('hubNewProperty'),
                label: hubTileLabel(loc, newProperty),
                icon: Icons.add,
                expanded: true,
                onPressed: () async {
                  final cubit = context.read<MyLandCubit>();
                  await context.push(newProperty.route);
                  if (!cubit.isClosed) await cubit.load();
                },
              ),
            ),
            const MyLandProperties(),
            tiles,
          ],
        ),
      ),
    );
  }
}

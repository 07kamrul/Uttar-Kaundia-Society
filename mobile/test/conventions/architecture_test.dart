import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Layer rules from `.claude/rules/dart/architecture.md`.
///
/// The `_known…` sets list what broke a rule before the rule existed. Never add
/// to them: fix the import instead. When an entry is fixed the test fails until
/// the entry is removed, so the lists can only shrink.
const _knownDomainImports = <String>{
  'lib/features/dashboard/domain/entity/public_stats.dart -> lib/features/dashboard/data/dto/public_stats_dto.dart',
  'lib/features/management/domain/fee_payment_entities.dart -> lib/features/registers/data/registers_json.dart',
  'lib/features/management/domain/fee_type_entities.dart -> lib/features/registers/data/registers_json.dart',
  'lib/features/management/domain/verification_row.dart -> lib/features/registers/data/registers_json.dart',
  'lib/features/neighbours/domain/neighbour_mappers.dart -> lib/features/neighbours/data/neighbour_dtos.dart',
  'lib/features/plot_boundary/domain/land_mappers.dart -> lib/features/plot_boundary/data/land_data_dtos.dart',
  'lib/features/plot_boundary/domain/map_tile_session.dart -> package:flutter/foundation.dart',
  'lib/features/plot_boundary/domain/plot_boundary_mappers.dart -> lib/features/plot_boundary/data/plot_boundary_dtos.dart',
};

const _knownBlocImports = <String>{
  'lib/features/settings/settings_bloc.dart -> package:flutter/material.dart',
};

const _knownDioImports = <String>{
  'lib/features/management/presentation/bloc/payment_accounts_cubit.dart -> package:dio/dio.dart',
  'lib/features/member/presentation/bloc/profile_bloc.dart -> package:dio/dio.dart',
  'lib/features/member/presentation/bloc/property_request_form_bloc.dart -> package:dio/dio.dart',
  'lib/features/registers/pages/fund_audit_section.dart -> package:dio/dio.dart',
  'lib/features/registers/presentation/bloc/fund_controls_cubit.dart -> package:dio/dio.dart',
};

const _knownFeatureImportsInShared = <String>{
  'lib/shared/widgets/payment_method_widgets.dart -> lib/features/registration/domain/registration_form.dart',
};

const _knownFeatureCycles = <String>{
  'applicant <-> registration',
  'governance <-> member',
  'management <-> member',
  'member <-> registers',
  'member <-> settings',
};

/// The only files outside `features/` that may know the features: they wire the app together.
const _compositionRoots = {'lib/core/router/app_router.dart', 'lib/core/di/injector.dart'};

const _ownPackage = 'package:kaundia_app/';

typedef _Import = ({String from, String to});

/// Every import and export in `lib/`; paths inside the app are resolved to `lib/...`.
List<_Import> _readImports() {
  final directive = RegExp(r"^(?:import|export)\s+'([^']+)'", multiLine: true);
  return [
    for (final file in Directory('lib').listSync(recursive: true).whereType<File>())
      if (file.path.endsWith('.dart') && !file.path.startsWith('lib/l10n/'))
        for (final match in directive.allMatches(file.readAsStringSync()))
          (from: file.path, to: _resolve(file.path, match.group(1)!)),
  ];
}

String _resolve(String from, String target) {
  if (target.startsWith(_ownPackage)) return 'lib/${target.substring(_ownPackage.length)}';
  if (target.contains(':')) return target;
  return Uri.parse(from).resolve(target).path;
}

final _featurePath = RegExp(r'^lib/features/([^/]+)/');

String? _featureOf(String path) => _featurePath.firstMatch(path)?.group(1);

bool _isFeatureLayer(String path, String layer) => RegExp('^lib/features/[^/]+/$layer/').hasMatch(path);

bool _isUi(String path) => RegExp(r'^lib/features/.*/(presentation|pages|widgets|bloc)/').hasMatch(path);

bool _isBloc(String path) => path.contains('/bloc/') || path.endsWith('_bloc.dart') || path.endsWith('_cubit.dart');

bool _isFlutterUi(String target) =>
    RegExp(r'^package:(flutter/(material|widgets|cupertino)\.dart$|material_ui/|cupertino_ui/)').hasMatch(target);

void main() {
  final imports = _readImports();

  Set<String> offenders(bool Function(_Import import) breaksRule) => {
        for (final import in imports)
          if (breaksRule(import)) '${import.from} -> ${import.to}',
      };

  test('the scan sees the app', () {
    expect(imports.where((i) => _featureOf(i.to) != null), isNotEmpty);
  });

  test('domain knows neither the data layer, nor the screens, nor Flutter, nor dio', () {
    expect(
      offenders((i) =>
          _isFeatureLayer(i.from, 'domain') &&
          (_isFeatureLayer(i.to, 'data') ||
              _isUi(i.to) ||
              i.to.startsWith('package:flutter/') ||
              _isFlutterUi(i.to) ||
              i.to.startsWith('package:dio/'))),
      _knownDomainImports,
    );
  });

  test('data knows neither the screens nor Flutter widgets', () {
    expect(offenders((i) => _isFeatureLayer(i.from, 'data') && (_isUi(i.to) || _isFlutterUi(i.to))), isEmpty);
  });

  test('blocs and cubits do not import Flutter widgets', () {
    expect(offenders((i) => _isBloc(i.from) && _isFlutterUi(i.to)), _knownBlocImports);
  });

  test('inside features only the data layer uses dio', () {
    expect(
      offenders((i) =>
          _featureOf(i.from) != null && !_isFeatureLayer(i.from, 'data') && i.to.startsWith('package:dio/')),
      _knownDioImports,
    );
  });

  test('core and shared do not depend on features', () {
    expect(
      offenders((i) =>
          RegExp(r'^lib/(core|shared)/').hasMatch(i.from) &&
          !_compositionRoots.contains(i.from) &&
          _featureOf(i.to) != null),
      _knownFeatureImportsInShared,
    );
  });

  test('two features do not import each other', () {
    final edges = {
      for (final i in imports)
        if (_featureOf(i.from) case final from?)
          if (_featureOf(i.to) case final to? when from != to) (from, to),
    };
    final cycles = {
      for (final (from, to) in edges)
        if (from.compareTo(to) < 0 && edges.contains((to, from))) '$from <-> $to',
    };
    expect(cycles, _knownFeatureCycles);
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injector.dart';
import '../../../../core/feature_flags/feature_flags_service.dart';
import '../../../../core/network/api_client.dart';
import '../../../registration/data/config_list_repository.dart';
import '../../../registration/data/fee_repository.dart';
import '../../../registration/data/geo_repository.dart';
import '../../../registration/data/registration_config_repository.dart';
import '../../../registration/data/registration_draft_service.dart';
import '../../../registration/domain/reg_flags.dart';
import '../../../registration/presentation/bloc/registration_bloc.dart';
import '../../../registration/presentation/pages/registration_page.dart';
import '../../data/applicant_repository.dart';
import '../widgets/back_to_application.dart';

/// `/application/edit`: the registration wizard filled with the applicant's own
/// returned application. Submitting saves the same record and resubmits it.
class ApplicationEditPage extends StatelessWidget {
  const ApplicationEditPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) {
        final flags = sl<FeatureFlagsService>();
        final repository = ApplicantRepository(
          apiClient: sl<ApiClient>(),
          flagsProvider: () => RegFlags.from(flags.isEnabled),
        );
        return RegistrationBloc(
          registrationRepository: repository,
          loadCorrection: repository.loadCorrection,
          flagsService: flags,
          registrationConfigRepository: RegistrationConfigRepository(apiClient: sl()),
          feeRepository: FeeRepository(apiClient: sl()),
          geoRepository: GeoRepository(apiClient: sl()),
          configListRepository: ConfigListRepository(apiClient: sl()),
          draftService: RegistrationDraftService(preferences: sl()),
        )..add(const RegistrationStarted());
      },
      child: const BackToApplication(child: RegistrationWizardView(isCorrection: true)),
    );
  }
}

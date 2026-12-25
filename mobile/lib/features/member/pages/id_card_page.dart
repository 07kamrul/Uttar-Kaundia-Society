import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/di/injector.dart';
import '../../../core/network/api_client.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/utils/download_utils.dart';
import '../../../shared/widgets/widgets.dart';
import '../../governance/presentation/list_form_cubit.dart';
import '../data/member_repository.dart';
import '../domain/member_entities.dart';
import '../presentation/widgets/id_card_faces.dart';
import '../presentation/widgets/member_ui.dart';

/// Turns the sheet under the key into PNG bytes; injectable for tests.
typedef CardCapture = Future<List<int>> Function(GlobalKey boundary);

Future<void> openIdCard(BuildContext context) => Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute<void>(fullscreenDialog: true, builder: (_) => const IdCardPage()),
    );

class IdCardCubit extends ListFormCubit<MemberProfile> {
  IdCardCubit(this._repo);

  final MemberRepository _repo;

  @override
  Future<MemberProfile> fetch() => _repo.getProfile();
}

/// The member's ID card: front and back, and a PNG with both.
class IdCardPage extends StatelessWidget {
  const IdCardPage({
    super.key,
    this.repository,
    this.capture = captureIdCard,
    this.openFile = saveAndOpenFile,
  });

  final MemberRepository? repository;
  final CardCapture capture;
  final FileOpener openFile;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocProvider(
      create: (_) => IdCardCubit(repository ?? MemberRepository(apiClient: sl<ApiClient>()))..load(),
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.idCardTitle)),
        body: BlocBuilder<IdCardCubit, ListFormState<MemberProfile>>(
          builder: (context, state) {
            final profile = state.data;
            if (profile != null) return _CardView(profile: profile, capture: capture, openFile: openFile);
            if (state.loadError == null) return const SkeletonLoader(lines: 6);
            return InlineError(message: l10n.idCardLoadError, onRetry: context.read<IdCardCubit>().load);
          },
        ),
      ),
    );
  }
}

class _CardView extends StatefulWidget {
  const _CardView({required this.profile, required this.capture, required this.openFile});

  final MemberProfile profile;
  final CardCapture capture;
  final FileOpener openFile;

  @override
  State<_CardView> createState() => _CardViewState();
}

class _CardViewState extends State<_CardView> {
  static const _maxWidth = 640.0;

  final _sheet = GlobalKey();
  bool _isFront = true;
  bool _isPreparing = false;
  bool _failed = false;

  Future<void> _download() async {
    setState(() {
      _isPreparing = true;
      _failed = false;
    });
    var failed = false;
    try {
      // The sheet is only built for the download; wait until it is there.
      await WidgetsBinding.instance.endOfFrame;
      final bytes = await widget.capture(_sheet);
      final id = widget.profile.memberId;
      await widget.openFile(bytes, 'id-card-${id.isEmpty ? 'member' : id}.png');
    } catch (_) {
      failed = true;
    }
    if (!mounted) return;
    setState(() {
      _isPreparing = false;
      _failed = failed;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Stack(children: [
      // Painted outside the visible area, never read out.
      if (_isPreparing)
        Positioned(
          left: -idCardSize.width * 2,
          top: 0,
          child: ExcludeSemantics(child: IdCardSheet(boundaryKey: _sheet, profile: widget.profile)),
        ),
      PageBody(maxWidth: _maxWidth, children: [
        Gutter(
          vertical: 12,
          child: SegmentedButton<bool>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(value: true, label: Text(l10n.idCardFront)),
              ButtonSegment(value: false, label: Text(l10n.idCardBack)),
            ],
            selected: {_isFront},
            onSelectionChanged: (s) => setState(() => _isFront = s.first),
          ),
        ),
        Gutter(
          vertical: 4,
          child: Material(
            elevation: 3,
            color: Colors.white,
            clipBehavior: Clip.antiAlias,
            borderRadius: BorderRadius.circular(10),
            child: InkWell(
              key: const Key('idCardFace'),
              onTap: () => setState(() => _isFront = !_isFront),
              child: AspectRatio(
                aspectRatio: idCardSize.aspectRatio,
                child: FittedBox(
                  child: _isFront ? IdCardFront(profile: widget.profile) : IdCardBack(profile: widget.profile),
                ),
              ),
            ),
          ),
        ),
        Gutter(
          vertical: 8,
          child: Text(
            l10n.idCardFlipHint,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
        if (_failed) NoticeBanner(tone: NoticeTone.error, message: l10n.idCardDownloadError),
        Gutter(
          vertical: 8,
          child: AppButton(
            key: const Key('idCardDownload'),
            label: _isPreparing ? l10n.idCardPreparing : l10n.idCardDownload,
            icon: Icons.download_outlined,
            expanded: true,
            loading: _isPreparing,
            onPressed: _download,
          ),
        ),
      ]),
    ]);
  }
}

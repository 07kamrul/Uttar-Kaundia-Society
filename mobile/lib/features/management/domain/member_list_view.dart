import 'dart:math' as math;

import '../../../core/enums/enums.dart';
import 'admin_entities.dart';

/// What the members list shows of all [members]: the server sends everyone, so
/// filtering and paging happen here (Angular members-list).
class MemberListView {
  const MemberListView({required this.members, this.status, this.dueOnly = false, int page = 1})
      : _wantedPage = page;

  static const pageSize = 20;

  final List<Member> members;

  /// Null shows every status.
  final SubmissionStatus? status;
  final bool dueOnly;
  final int _wantedPage;

  List<Member> get filtered => [
        for (final m in members)
          if ((status == null || m.status == status) &&
              (!dueOnly || (m.status == SubmissionStatus.approved && m.dueInstallments > 0)))
            m,
      ];

  int get pageCount => math.max(1, (filtered.length / pageSize).ceil());

  /// Never past the last page, also after a deletion made the list shorter.
  int get page => _wantedPage.clamp(1, pageCount);

  List<Member> get rows => filtered.skip((page - 1) * pageSize).take(pageSize).toList(growable: false);

  int get rangeStart => filtered.isEmpty ? 0 : (page - 1) * pageSize + 1;
  int get rangeEnd => math.min(page * pageSize, filtered.length);

  bool get hasPrevious => page > 1;
  bool get hasNext => page < pageCount;
}

import 'package:flutter/material.dart';

import '../../../../core/validation/bd_input.dart' show toAsciiDigits;
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/widgets.dart';
import '../../domain/resolution_book_entities.dart';

/// Lets one or several members be chosen from a searchable list. Null when
/// the sheet is closed without choosing.
Future<List<MemberRef>?> showMemberPicker(
  BuildContext context, {
  required String title,
  required List<MemberRef> members,
  List<MemberRef> selected = const [],
  bool multiple = false,
}) =>
    showModalBottomSheet<List<MemberRef>>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (_) => _PickerSheet(title: title, members: members, selected: selected, multiple: multiple),
    );

class _PickerSheet extends StatefulWidget {
  const _PickerSheet({required this.title, required this.members, required this.selected, required this.multiple});

  final String title;
  final List<MemberRef> members;
  final List<MemberRef> selected;
  final bool multiple;

  @override
  State<_PickerSheet> createState() => _PickerSheetState();
}

class _PickerSheetState extends State<_PickerSheet> {
  static const _heightFactor = 0.85;

  String _query = '';
  late List<MemberRef> _selected = widget.selected;

  List<MemberRef> get _matches {
    final q = toAsciiDigits(_query.trim()).toLowerCase();
    if (q.isEmpty) return widget.members;
    return [
      for (final m in widget.members)
        if (m.fullName.toLowerCase().contains(q) || (m.memberId ?? '').toLowerCase().contains(q)) m,
    ];
  }

  bool _isSelected(MemberRef m) => _selected.any((s) => s.id == m.id);

  void _toggle(MemberRef m) => setState(() => _selected = _isSelected(m)
      ? [for (final s in _selected) if (s.id != m.id) s]
      : [..._selected, m]);

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final matches = _matches;
    return FractionallySizedBox(
      heightFactor: _heightFactor,
      child: Padding(
        padding: EdgeInsets.fromLTRB(16, 0, 16, MediaQuery.viewInsetsOf(context).bottom + 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(widget.title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            TextField(
              key: const Key('memberPickerSearch'),
              decoration: InputDecoration(
                labelText: loc.rbFormPickMembersSearch,
                prefixIcon: const Icon(Icons.search),
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: matches.isEmpty
                  ? EmptyState(message: loc.rbFormPickMembersEmpty, icon: Icons.person_search_outlined)
                  : ListView.builder(itemCount: matches.length, itemBuilder: (_, i) => _tile(matches[i])),
            ),
            if (widget.multiple)
              AppButton(
                key: const Key('memberPickerDone'),
                label: loc.rbFormPickMembersDone,
                expanded: true,
                onPressed: () => Navigator.of(context).pop(_selected),
              ),
          ],
        ),
      ),
    );
  }

  Widget _tile(MemberRef m) {
    final code = m.memberId == null ? null : Text(m.memberId!);
    if (widget.multiple) {
      return CheckboxListTile(
        title: Text(m.fullName),
        subtitle: code,
        value: _isSelected(m),
        onChanged: (_) => _toggle(m),
      );
    }
    return ListTile(
      title: Text(m.fullName),
      subtitle: code,
      selected: _isSelected(m),
      trailing: _isSelected(m) ? const Icon(Icons.check) : null,
      onTap: () => Navigator.of(context).pop([m]),
    );
  }
}

/// A field that shows the chosen name and opens the picker.
class MemberPickerField extends StatelessWidget {
  const MemberPickerField({
    super.key,
    required this.label,
    required this.value,
    required this.onTap,
    this.hint,
    this.onCleared,
    this.icon = Icons.person_outline,
  });

  final String label;
  final String value;
  final VoidCallback onTap;
  final String? hint;

  /// Null hides the clear button.
  final VoidCallback? onCleared;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        child: InkWell(
          onTap: onTap,
          child: InputDecorator(
            isEmpty: value.isEmpty && hint == null,
            decoration: InputDecoration(
              labelText: label,
              prefixIcon: Icon(icon),
              suffixIcon: value.isNotEmpty && onCleared != null
                  ? IconButton(
                      tooltip: MaterialLocalizations.of(context).deleteButtonTooltip,
                      icon: const Icon(Icons.close),
                      onPressed: onCleared,
                    )
                  : const Icon(Icons.arrow_drop_down),
            ),
            child: Text(value.isEmpty ? hint ?? '' : value, maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
        ),
      );
}

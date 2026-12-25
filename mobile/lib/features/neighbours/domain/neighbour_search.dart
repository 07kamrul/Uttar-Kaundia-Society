import '../../../core/validation/bd_input.dart' show toAsciiDigits;
import 'neighbour_entities.dart';

/// Client-side filter over owner name, mobile, dag numbers and land quantity
/// (Angular `filteredGroups`). Digits match in either script. Groups without a
/// hit are dropped, except own plots that have no usable dag: those keep their
/// hint to switch the dag type.
List<NeighbourGroup> filterNeighbourGroups(List<NeighbourGroup> groups, String query) {
  final needle = _normalize(query.trim());
  if (needle.isEmpty) return groups;
  bool matches(NeighbourOwner o) => [o.ownerName, o.mobile, o.rsDag, o.csDag, o.landQuantity]
      .any((value) => value != null && _normalize(value).contains(needle));
  return [
    for (final g in groups)
      if (!g.own.hasDag || g.owners.any(matches))
        NeighbourGroup(
          own: g.own,
          sameDagOwners: g.sameDagOwners.where(matches).toList(),
          neighbours: g.neighbours.where(matches).toList(),
        ),
  ];
}

String _normalize(String text) => toAsciiDigits(text).toLowerCase();

final _plainNumber = RegExp(r'^\d+(\.\d+)?$');

/// Only a clean number carries the land unit; shares ("3/1") are shown as is.
bool isPlainQuantity(String quantity) => _plainNumber.hasMatch(toAsciiDigits(quantity).trim());

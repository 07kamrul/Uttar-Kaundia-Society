import '../../../core/phone/phone.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/member_entities.dart';

/// What the ID card prints (Angular IdCardModalComponent).
const _none = '—';

/// Same content as the web card, so one scanner reads both.
String idCardQrData(MemberProfile p) => 'KAUNDIA|${p.memberId}|${p.fullName}';

String idCardOr(String? value) => (value ?? '').trim().isEmpty ? _none : value!.trim();

/// `05/01/1990`; text that is not a date is printed as it is.
String idCardDate(String? iso) {
  final text = idCardOr(iso);
  final date = DateTime.tryParse(text);
  if (date == null) return text;
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(date.day)}/${two(date.month)}/${date.year}';
}

String idCardPhone(String? phone, String lang) => idCardOr(formatPhoneInternational(phone, lang: lang));

String idCardEmergency(MemberProfile p, String lang) {
  if ((p.urgentContactMobile ?? '').isEmpty) return _none;
  return _join([p.urgentContactName, idCardPhone(p.urgentContactMobile, lang)], ' · ');
}

String idCardShortAddress(MemberProfile p) => _join([
      _firstOf(p.currentUpazila, p.permanentUpazila),
      _firstOf(p.currentDistrict, p.permanentDistrict),
    ]);

String idCardFullAddress(MemberProfile p) {
  final current = _join([
    p.currentHouse, p.currentRoad, p.currentPostOffice, //
    p.currentUpazila, p.currentDistrict, p.currentDivision,
  ]);
  if (current != _none) return current;
  return _join([
    p.permanentHouse, p.permanentRoad, p.permanentPostOffice, //
    p.permanentUpazila, p.permanentDistrict, p.permanentDivision,
  ]);
}

String idCardStatus(AppLocalizations l, String status) => switch (status.toLowerCase()) {
      'approved' => l.idCardStatusApproved,
      'applicant' => l.idCardStatusApplicant,
      'rejected' => l.idCardStatusRejected,
      _ => l.idCardStatusPending,
    };

String? _firstOf(String? a, String? b) => (a ?? '').isEmpty ? b : a;

String _join(List<String?> parts, [String separator = ', ']) =>
    idCardOr(parts.where((s) => (s ?? '').trim().isNotEmpty).join(separator));

import '../../../l10n/app_localizations.dart';

/// The type that opens the "which other" field.
const otherPropertyType = 'অন্যান্য';

/// Display label of a stored (Bangla) property type; types the committee added
/// itself have no translation and are shown as stored.
String propertyTypeLabel(AppLocalizations loc, String type) => switch (type) {
      'জমি' => loc.registrationPropertyTypeOptionsLand,
      'বাড়ি' => loc.registrationPropertyTypeOptionsHouse,
      'ফ্ল্যাট' => loc.registrationPropertyTypeOptionsFlat,
      'প্লট' => loc.registrationPropertyTypeOptionsPlot,
      otherPropertyType => loc.registrationPropertyTypeOptionsOther,
      _ => type,
    };

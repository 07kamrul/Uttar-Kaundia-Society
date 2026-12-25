import '../../../core/enums/enums.dart';
import 'reg_flags.dart';
import 'registration_form.dart';

/// Builds the JSON `payload` form field for POST /submissions, mirroring
/// Angular registration.service.ts submit() exactly (snake_case keys,
/// joint_owner_count only present as a number when ownership is 'যৌথ',
/// applicable_docs as [{doc_type}], nominees verbatim).
///
/// Fee-derived amounts are supplied by the caller from the live fee settings /
/// subscription quote — they are never stored on the form.
Map<String, dynamic> buildRegistrationPayload(
  RegistrationForm form, {
  required String admissionFee,
  required String subscription,
  RegFlags flags = RegFlags.off,
  String? consentVersion,
}) {
  Map<String, dynamic>? addressToJson(AddressDetail a) => {
        'house': a.house,
        'road': a.road,
        'post_office': a.postOffice,
        'upazila': a.upazila,
        'district': a.district,
        'division': a.division,
      };

  final abroad = flags.abroadAddress && form.currentAddressAbroad;
  final nationality = flags.hideNationality && form.nationality.trim().isEmpty
      ? 'বাংলাদেশী'
      : form.nationality;

  return {
    'full_name': form.fullName,
    'father_or_husband': form.fatherOrHusband,
    'mother': form.mother,
    'dob': form.dob,
    'nationality': nationality,
    'occupation': form.occupation,
    'nid': form.nid,
    'mobile': form.mobile,
    'gender': form.gender.apiValue,
    'email': form.email,
    'permanent_address': addressToJson(form.permanentAddress),
    'current_address': abroad ? null : addressToJson(form.currentAddress),
    if (abroad) ...{
      'current_address_abroad': true,
      'current_country': form.currentCountry.trim().toUpperCase(),
      'current_city': form.currentCity.trim(),
      'current_address_text': form.currentAddressText.trim(),
    },
    if (flags.simplifiedUi && form.hasWhatsapp != null) 'has_whatsapp': form.hasWhatsapp,
    if (flags.simplifiedUi && (consentVersion?.isNotEmpty ?? false)) 'consent_version': consentVersion,
    'urgent_contact_name': form.urgentContactName,
    'urgent_contact_relation': form.urgentContactRelation,
    'urgent_contact_mobile': form.urgentContactMobile,
    'urgent_contact_address': form.urgentContactAddress,
    'admission_fee': admissionFee,
    'subscription': subscription,
    'receipt_no': form.receiptNo,
    'payment_method': form.paymentMethod.canonicalKey,
    if (form.paymentAccountId != null) 'payment_account_id': form.paymentAccountId,
    'member_signature': form.memberSignature,
    'submission_date': form.submissionDate,
    'properties': [
      for (final p in form.properties)
        {
          'property_type': p.propertyType,
          'property_type_other': p.propertyTypeOther,
          'khatian_no': p.khatianNo,
          'dag_no_cs': p.dagNoCs,
          'dag_no_rs': p.dagNoRs,
          if (flags.dagUnknown && p.dagUnknown) 'dag_unknown': true,
          'holding_number': p.holdingNumber,
          'land_quantity': p.landQuantity,
          'my_share_quantity': p.myShareQuantity,
          'ownership': p.ownership == OwnershipType.joint
              ? OwnershipTypeX.jointSentinel
              : 'একক',
          'joint_owner_count': p.isJoint ? p.jointOwnerCount : null,
          'applicable_docs': [
            for (final doc in p.applicableDocs)
              if (!flags.minOneProof || doc.hasFile) 
                {
                  'doc_type': doc.type,
                  if (!doc.hasUpload && doc.hasFile) 'existing_file_path': doc.storedPath,
                },
          ],
        },
    ],
    'nominees': [
      for (final n in form.nominees)
        {'name': n.name, 'relation': n.relation, 'mobile': n.mobile, 'address': n.address},
    ],
  };
}

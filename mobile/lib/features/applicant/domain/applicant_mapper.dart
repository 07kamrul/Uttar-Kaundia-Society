import '../../../core/enums/enums.dart';
import '../../registration/domain/registration_form.dart';
import 'applicant_application.dart';
import 'application_review.dart';

String _str(Object? v) => v?.toString() ?? '';

List<Map<dynamic, dynamic>> _maps(Object? raw) => [
      if (raw is List)
        for (final item in raw)
          if (item is Map) item,
    ];

String _fileName(String path) => path.split('/').last;

FileRef? _storedFile(Object? path) {
  final value = _str(path);
  return value.isEmpty ? null : FileRef(fileName: _fileName(value), storedPath: value);
}

/// Port of Angular applicant.service.ts toApplicantApplication.
ApplicantApplication applicantApplicationFromApi(Map<dynamic, dynamic> res) {
  final app = res['application'] as Map<dynamic, dynamic>;
  final photo = _str(app['member_photo_path']);
  return ApplicantApplication(
    id: _str(app['id']),
    fullName: _str(app['full_name']),
    status: SubmissionStatusX.fromName(app['status'] as String?),
    canEdit: res['can_edit'] == true,
    rejectionReason: res['rejection_reason'] as String?,
    correctionFields: CorrectionField.listFromApi(res['correction_fields']),
    reviews: [for (final r in _maps(res['reviews'])) ApplicationReview.fromApi(r)],
    resubmissionCount: (app['resubmission_count'] as num?)?.toInt() ?? 0,
    photoPath: photo.isEmpty ? null : photo,
    submittedAt: DateTime.tryParse(_str(app['created_at'])),
    resubmittedAt: DateTime.tryParse(_str(app['resubmitted_at'])),
    form: registrationFormFromApi(app),
  );
}

/// Stored application -> wizard form value.
RegistrationForm registrationFormFromApi(Map<dynamic, dynamic> app) {
  final properties = [for (final p in _maps(app['properties'])) _property(p)];
  final nominees = [for (final n in _maps(app['nominees'])) _nominee(n)];
  return RegistrationForm(
    fullName: _str(app['full_name']),
    fatherOrHusband: _str(app['father_or_husband']),
    mother: _str(app['mother']),
    dob: _str(app['dob']),
    nationality: _str(app['nationality']),
    occupation: _str(app['occupation']),
    nid: _str(app['nid']),
    mobile: _str(app['mobile']),
    gender: GenderX.fromApi(app['gender'] as String?),
    email: _str(app['email']),
    hasWhatsapp: app['has_whatsapp'] == true,
    permanentAddress: _address(app, 'permanent'),
    currentAddress: _address(app, 'current'),
    currentAddressAbroad: app['current_address_abroad'] == true,
    currentCountry: _str(app['current_country']),
    currentCity: _str(app['current_city']),
    currentAddressText: _str(app['current_address_text']),
    urgentContactName: _str(app['urgent_contact_name']),
    urgentContactRelation: _str(app['urgent_contact_relation']),
    urgentContactMobile: _str(app['urgent_contact_mobile']),
    urgentContactAddress: _str(app['urgent_contact_address']),
    propertyCount: properties.isEmpty ? null : properties.length,
    properties: properties,
    nominees: nominees.isEmpty ? const [Nominee()] : nominees,
    receiptNo: _str(app['receipt_no']),
    paymentMethod: PaymentMethodX.fromApi(app['payment_method'] as String?),
    paymentAccountId: (app['payment_account_id'] as num?)?.toInt(),
    receiptFile: _storedFile(app['receipt_photo_path']),
    memberPhoto: _storedFile(app['member_photo_path']),
    memberSignature: _str(app['member_signature']),
    submissionDate: _str(app['submission_date']),
    // declarationAccepted stays false: it is re-confirmed on every resubmission.
  );
}

AddressDetail _address(Map<dynamic, dynamic> app, String prefix) => AddressDetail(
      house: _str(app['${prefix}_house']),
      road: _str(app['${prefix}_road']),
      postOffice: _str(app['${prefix}_post_office']),
      upazila: _str(app['${prefix}_upazila']),
      district: _str(app['${prefix}_district']),
      division: _str(app['${prefix}_division']),
    );

Nominee _nominee(Map<dynamic, dynamic> n) => Nominee(
      name: _str(n['name']),
      relation: _str(n['relation']),
      mobile: _str(n['mobile']),
      address: _str(n['address']),
    );

PropertyItem _property(Map<dynamic, dynamic> p) {
  final ownership = _str(p['ownership']);
  return PropertyItem(
    propertyType: [
      if (p['property_type'] is List)
        for (final t in p['property_type'] as List) t.toString(),
    ],
    propertyTypeOther: _str(p['property_type_other']),
    khatianNo: _str(p['khatian_no']),
    dagUnknown: p['dag_unknown'] == true,
    dagNoCs: _str(p['dag_no_cs']),
    dagNoRs: _str(p['dag_no_rs']),
    holdingNumber: _str(p['holding_number']),
    landQuantity: _str(p['land_quantity']),
    myShareQuantity: _str(p['my_share_quantity']),
    ownership: ownership.isEmpty ? OwnershipType.unknown : OwnershipTypeX.fromApi(ownership),
    jointOwnerCount: (p['joint_owner_count'] as num?)?.toInt(),
    applicableDocs: [for (final d in _maps(p['applicable_docs'])) _document(d)],
  );
}

ApplicableDoc _document(Map<dynamic, dynamic> d) {
  final path = _str(d['file_path']);
  return ApplicableDoc(
    type: _str(d['doc_type']),
    fileName: path.isEmpty ? '' : _fileName(path),
    storedPath: path.isEmpty ? null : path,
  );
}

/// One code per payment method: older rows hold free text ("Bank Transfer"),
/// newer ones the code itself.
String paymentMethodCode(String? raw) => switch ((raw ?? '').trim().toLowerCase()) {
      'bank transfer' || 'bank_transfer' => 'bank',
      final code => code,
    };

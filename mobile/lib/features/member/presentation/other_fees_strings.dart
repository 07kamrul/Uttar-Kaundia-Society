/// "maintenance_fee" -> "Maintenance Fee" when the catalog has no label.
String humanizeFeeKey(String key) => key
    .split('_')
    .where((w) => w.isNotEmpty)
    .map((w) => '${w[0].toUpperCase()}${w.substring(1)}')
    .join(' ');

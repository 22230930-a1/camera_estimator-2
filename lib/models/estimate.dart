class Estimate {
  final int id;
  final String customerName;
  final String phone;
  final String cameraType;
  final int cameraCount;
  final String nvrType;
  final String installationType;
  final int cableMeters;
  final double totalPrice;
  final String notes;

  Estimate({
    required this.id,
    required this.customerName,
    required this.phone,
    required this.cameraType,
    required this.cameraCount,
    required this.nvrType,
    required this.installationType,
    required this.cableMeters,
    required this.totalPrice,
    required this.notes,
  });

  factory Estimate.fromJson(Map<String, dynamic> json) {
    return Estimate(
      id: int.tryParse(json['id'].toString()) ?? 0,
      customerName: json['customer_name']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      cameraType: json['camera_type']?.toString() ?? '',
      cameraCount: int.tryParse(json['camera_count'].toString()) ?? 0,
      nvrType: json['nvr_type']?.toString() ?? '',
      installationType: json['installation_type']?.toString() ?? '',
      cableMeters: int.tryParse(json['cable_meters'].toString()) ?? 0,
      totalPrice: double.tryParse(json['total_price'].toString()) ?? 0.0,
      notes: json['notes']?.toString() ?? '',
    );
  }
}
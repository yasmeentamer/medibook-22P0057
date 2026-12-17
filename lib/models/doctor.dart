 class Doctor {
  const Doctor({
    required this.id,
    required this.name,
    required this.city,
    required this.phone,
  });

  final int id;
  final String name;
  final String city; 
  final String phone;
  
  factory Doctor.fromJson(Map<String, dynamic> json) {
    final address = json['address'] as Map?;
    return Doctor(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String? ?? '',
      city: address?['city'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
    );
  }
}

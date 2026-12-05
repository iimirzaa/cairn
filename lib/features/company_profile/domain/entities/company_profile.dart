class CompanyProfile {
  const CompanyProfile({
    required this.legalName, required this.addressLine1, this.addressLine2 = '',
    required this.city, this.state = '', this.postalCode = '', required this.country,
    required this.fleetSize, this.registrationNumber = '',
  });

  final String legalName, addressLine1, addressLine2, city, state, postalCode, country;
  final String registrationNumber;
  final int fleetSize;

  Map<String, dynamic> toMap() => {
    'legalName': legalName, 'addressLine1': addressLine1, 'addressLine2': addressLine2,
    'city': city, 'state': state, 'postalCode': postalCode, 'country': country,
     'fleetSize': fleetSize,
    'registrationNumber': registrationNumber,
  };

  factory CompanyProfile.fromMap(Map<String, dynamic> map) => CompanyProfile(
    legalName: map['legalName']?.toString() ?? '',
    addressLine1: map['addressLine1']?.toString() ?? '',
    addressLine2: map['addressLine2']?.toString() ?? '',
    city: map['city']?.toString() ?? '', state: map['state']?.toString() ?? '',
    postalCode: map['postalCode']?.toString() ?? '', country: map['country']?.toString() ?? '',
   
    fleetSize: (map['fleetSize'] as num?)?.toInt() ?? 1,
    registrationNumber: map['registrationNumber']?.toString() ?? '',
  );
}

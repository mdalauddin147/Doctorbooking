import 'user_model.dart';

class PatientModel extends UserModel {
  // Basic Information (Mandatory)
  final String gender;
  final DateTime dateOfBirth;
  final String phoneNumber;

  // Contact & Address Details
  final String country;
  final String state;
  final String city;
  final String streetAddress;
  final String emergencyContactName;
  final String emergencyContactPhone;

  // Medical Information (Core)
  final String bloodGroup;
  final double height; // in cm
  final double weight; // in kg
  final List<String> knownAllergies;
  final List<String> chronicDiseases;
  final String currentMedications;
  final String pastSurgeries;
  final String disabilities;

  // Lifestyle & Habits (Optional)
  final bool isSmoking;
  final bool isAlcohol;
  final String exerciseLevel; // Low, Medium, High
  final String dietPreference;

  // Medical Records & Documents
  final List<String> medicalReportUrls;
  final List<String> prescriptionUrls;
  final List<String> labTestUrls;
  final List<String> scanReportUrls;

  // Insurance & Billing (Optional)
  final String? insuranceProvider;
  final String? policyNumber;
  final String? coverageDetails;

  // App Settings
  final Map<String, dynamic> notificationPreferences;
  final String languagePreference;
  final String theme; // Dark, Light
  final bool isTwoFactorEnabled;

  PatientModel({
    required super.uid,
    required super.email,
    required super.name,
    super.photoUrl,
    super.role = UserRole.patient,
    super.isVerified = false,
    required this.gender,
    required this.dateOfBirth,
    required this.phoneNumber,
    required this.country,
    required this.state,
    required this.city,
    required this.streetAddress,
    required this.emergencyContactName,
    required this.emergencyContactPhone,
    required this.bloodGroup,
    required this.height,
    required this.weight,
    this.knownAllergies = const [],
    this.chronicDiseases = const [],
    this.currentMedications = '',
    this.pastSurgeries = '',
    this.disabilities = '',
    this.isSmoking = false,
    this.isAlcohol = false,
    this.exerciseLevel = 'Low',
    this.dietPreference = '',
    this.medicalReportUrls = const [],
    this.prescriptionUrls = const [],
    this.labTestUrls = const [],
    this.scanReportUrls = const [],
    this.insuranceProvider,
    this.policyNumber,
    this.coverageDetails,
    this.notificationPreferences = const {'push': true, 'email': true},
    this.languagePreference = 'English',
    this.theme = 'Light',
    this.isTwoFactorEnabled = false,
  });

  int get age {
    final now = DateTime.now();
    int age = now.year - dateOfBirth.year;
    if (now.month < dateOfBirth.month ||
        (now.month == dateOfBirth.month && now.day < dateOfBirth.day)) {
      age--;
    }
    return age;
  }

  double get bmi {
    if (height <= 0) return 0;
    return weight / ((height / 100) * (height / 100));
  }

  @override
  Map<String, dynamic> toMap() {
    final map = super.toMap();
    map.addAll({
      'gender': gender,
      'dateOfBirth': dateOfBirth.toIso8601String(),
      'phoneNumber': phoneNumber,
      'country': country,
      'state': state,
      'city': city,
      'streetAddress': streetAddress,
      'emergencyContactName': emergencyContactName,
      'emergencyContactPhone': emergencyContactPhone,
      'bloodGroup': bloodGroup,
      'height': height,
      'weight': weight,
      'bmi': bmi,
      'age': age,
      'knownAllergies': knownAllergies,
      'chronicDiseases': chronicDiseases,
      'currentMedications': currentMedications,
      'pastSurgeries': pastSurgeries,
      'disabilities': disabilities,
      'isSmoking': isSmoking,
      'isAlcohol': isAlcohol,
      'exerciseLevel': exerciseLevel,
      'dietPreference': dietPreference,
      'medicalReportUrls': medicalReportUrls,
      'prescriptionUrls': prescriptionUrls,
      'labTestUrls': labTestUrls,
      'scanReportUrls': scanReportUrls,
      'insuranceProvider': insuranceProvider,
      'policyNumber': policyNumber,
      'coverageDetails': coverageDetails,
      'notificationPreferences': notificationPreferences,
      'languagePreference': languagePreference,
      'theme': theme,
      'isTwoFactorEnabled': isTwoFactorEnabled,
    });
    return map;
  }

  factory PatientModel.fromMap(Map<String, dynamic> map) {
    return PatientModel(
      uid: map['uid'] ?? '',
      email: map['email'] ?? '',
      name: map['name'] ?? '',
      photoUrl: map['photoUrl'],
      role: UserRole.patient,
      isVerified: map['isVerified'] ?? false,
      gender: map['gender'] ?? '',
      dateOfBirth: DateTime.parse(
        map['dateOfBirth'] ?? DateTime.now().toIso8601String(),
      ),
      phoneNumber: map['phoneNumber'] ?? '',
      country: map['country'] ?? '',
      state: map['state'] ?? '',
      city: map['city'] ?? '',
      streetAddress: map['streetAddress'] ?? '',
      emergencyContactName: map['emergencyContactName'] ?? '',
      emergencyContactPhone: map['emergencyContactPhone'] ?? '',
      bloodGroup: map['bloodGroup'] ?? '',
      height: (map['height'] ?? 0).toDouble(),
      weight: (map['weight'] ?? 0).toDouble(),
      knownAllergies: List<String>.from(map['knownAllergies'] ?? []),
      chronicDiseases: List<String>.from(map['chronicDiseases'] ?? []),
      currentMedications: map['currentMedications'] ?? '',
      pastSurgeries: map['pastSurgeries'] ?? '',
      disabilities: map['disabilities'] ?? '',
      isSmoking: map['isSmoking'] ?? false,
      isAlcohol: map['isAlcohol'] ?? false,
      exerciseLevel: map['exerciseLevel'] ?? 'Low',
      dietPreference: map['dietPreference'] ?? '',
      medicalReportUrls: List<String>.from(map['medicalReportUrls'] ?? []),
      prescriptionUrls: List<String>.from(map['prescriptionUrls'] ?? []),
      labTestUrls: List<String>.from(map['labTestUrls'] ?? []),
      scanReportUrls: List<String>.from(map['scanReportUrls'] ?? []),
      insuranceProvider: map['insuranceProvider'],
      policyNumber: map['policyNumber'],
      coverageDetails: map['coverageDetails'],
      notificationPreferences: Map<String, dynamic>.from(
        map['notificationPreferences'] ?? {},
      ),
      languagePreference: map['languagePreference'] ?? 'English',
      theme: map['theme'] ?? 'Light',
      isTwoFactorEnabled: map['isTwoFactorEnabled'] ?? false,
    );
  }
}

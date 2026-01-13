import 'user_model.dart';

enum VerificationStatus { pending, verified, rejected }

class DoctorModel extends UserModel {
  // Basic Information (Mandatory)
  final String gender;
  final String phoneNumber;
  final String medicalRegistrationNumber;
  final String specialization;
  final int yearsOfExperience;

  // Professional & Qualification Details
  final String highestQualification;
  final String university;
  final int graduationYear;
  final List<String> certificateUrls;
  final List<String> professionalMemberships;

  // Practice & Availability
  final String clinicName;
  final String clinicAddress;
  final double consultationFee;
  final List<String> availableDays;
  final Map<String, List<String>>
  availableTimeSlots; // e.g., {'Monday': ['09:00', '10:00']}
  final bool onlineConsultationEnabled;
  final Map<String, bool> enabledConsultationTypes; // {text, voice, video}

  // Medical Expertise
  final List<String> areasOfExpertise;
  final List<String> diseasesTreated;
  final List<String> proceduresPerformed;
  final List<String> languagesSpoken;

  // Ratings & Reviews (Inherited logic from previous version but expanded)
  final double rating;
  final int reviewsCount;

  // Account & App Settings
  final String availabilityStatus; // Online, Offline, Busy
  final bool callAutoRejectEnabled;
  final String languagePreference;
  final String theme; // Dark, Light

  // Verification & Admin Controls
  final VerificationStatus verificationStatus;
  final DateTime? adminApprovalDate;
  final List<String> verificationLogs;

  DoctorModel({
    required super.uid,
    required super.email,
    required super.name,
    super.photoUrl,
    super.role = UserRole.doctor,
    super.isVerified = false,
    required this.gender,
    required this.phoneNumber,
    required this.medicalRegistrationNumber,
    required this.specialization,
    required this.yearsOfExperience,
    required this.highestQualification,
    required this.university,
    required this.graduationYear,
    this.certificateUrls = const [],
    this.professionalMemberships = const [],
    required this.clinicName,
    required this.clinicAddress,
    required this.consultationFee,
    this.availableDays = const [],
    this.availableTimeSlots = const {},
    this.onlineConsultationEnabled = true,
    this.enabledConsultationTypes = const {
      'text': true,
      'voice': true,
      'video': true,
    },
    this.areasOfExpertise = const [],
    this.diseasesTreated = const [],
    this.proceduresPerformed = const [],
    this.languagesSpoken = const ['English'],
    this.rating = 0.0,
    this.reviewsCount = 0,
    this.availabilityStatus = 'Offline',
    this.callAutoRejectEnabled = false,
    this.languagePreference = 'English',
    this.theme = 'Light',
    this.verificationStatus = VerificationStatus.pending,
    this.adminApprovalDate,
    this.verificationLogs = const [],
  });

  // Backward compatible getters
  String get hospitalName => clinicName;
  List<String> get availability => availableDays;
  String get description => specialization;

  @override
  Map<String, dynamic> toMap() {
    final map = super.toMap();
    map.addAll({
      'gender': gender,
      'phoneNumber': phoneNumber,
      'medicalRegistrationNumber': medicalRegistrationNumber,
      'specialization': specialization,
      'yearsOfExperience': yearsOfExperience,
      'highestQualification': highestQualification,
      'university': university,
      'graduationYear': graduationYear,
      'certificateUrls': certificateUrls,
      'professionalMemberships': professionalMemberships,
      'clinicName': clinicName,
      'clinicAddress': clinicAddress,
      'consultationFee': consultationFee,
      'availableDays': availableDays,
      'availableTimeSlots': availableTimeSlots,
      'onlineConsultationEnabled': onlineConsultationEnabled,
      'enabledConsultationTypes': enabledConsultationTypes,
      'areasOfExpertise': areasOfExpertise,
      'diseasesTreated': diseasesTreated,
      'proceduresPerformed': proceduresPerformed,
      'languagesSpoken': languagesSpoken,
      'rating': rating,
      'reviewsCount': reviewsCount,
      'availabilityStatus': availabilityStatus,
      'callAutoRejectEnabled': callAutoRejectEnabled,
      'languagePreference': languagePreference,
      'theme': theme,
      'verificationStatus': verificationStatus.name,
      'adminApprovalDate': adminApprovalDate?.toIso8601String(),
      'verificationLogs': verificationLogs,
    });
    return map;
  }

  factory DoctorModel.fromMap(Map<String, dynamic> map) {
    return DoctorModel(
      uid: map['uid'] ?? '',
      email: map['email'] ?? '',
      name: map['name'] ?? '',
      photoUrl: map['photoUrl'],
      role: UserRole.doctor,
      isVerified: map['isVerified'] ?? false,
      gender: map['gender'] ?? '',
      phoneNumber: map['phoneNumber'] ?? '',
      medicalRegistrationNumber: map['medicalRegistrationNumber'] ?? '',
      specialization: map['specialization'] ?? '',
      yearsOfExperience: map['yearsOfExperience'] ?? 0,
      highestQualification: map['highestQualification'] ?? '',
      university: map['university'] ?? '',
      graduationYear: map['graduationYear'] ?? 0,
      certificateUrls: List<String>.from(map['certificateUrls'] ?? []),
      professionalMemberships: List<String>.from(
        map['professionalMemberships'] ?? [],
      ),
      clinicName: map['clinicName'] ?? '',
      clinicAddress: map['clinicAddress'] ?? '',
      consultationFee: (map['consultationFee'] ?? 0.0).toDouble(),
      availableDays: List<String>.from(map['availableDays'] ?? []),
      availableTimeSlots:
          (map['availableTimeSlots'] as Map?)?.map(
            (k, v) => MapEntry(k as String, List<String>.from(v as List)),
          ) ??
          {},
      onlineConsultationEnabled: map['onlineConsultationEnabled'] ?? true,
      enabledConsultationTypes: Map<String, bool>.from(
        map['enabledConsultationTypes'] ?? {},
      ),
      areasOfExpertise: List<String>.from(map['areasOfExpertise'] ?? []),
      diseasesTreated: List<String>.from(map['diseasesTreated'] ?? []),
      proceduresPerformed: List<String>.from(map['proceduresPerformed'] ?? []),
      languagesSpoken: List<String>.from(map['languagesSpoken'] ?? []),
      rating: (map['rating'] ?? 0.0).toDouble(),
      reviewsCount: map['reviewsCount'] ?? 0,
      availabilityStatus: map['availabilityStatus'] ?? 'Offline',
      callAutoRejectEnabled: map['callAutoRejectEnabled'] ?? false,
      languagePreference: map['languagePreference'] ?? 'English',
      theme: map['theme'] ?? 'Light',
      verificationStatus: VerificationStatus.values.firstWhere(
        (e) => e.name == map['verificationStatus'],
        orElse: () => VerificationStatus.pending,
      ),
      adminApprovalDate: map['adminApprovalDate'] != null
          ? DateTime.parse(map['adminApprovalDate'])
          : null,
      verificationLogs: List<String>.from(map['verificationLogs'] ?? []),
    );
  }
}

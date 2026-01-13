import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import '../../models/doctor_model.dart';
import '../../core/constants/app_colors.dart';

class DoctorProfileSetupScreen extends StatefulWidget {
  final String uid;
  final String email;
  final String name;

  const DoctorProfileSetupScreen({
    super.key,
    required this.uid,
    required this.email,
    required this.name,
  });

  @override
  State<DoctorProfileSetupScreen> createState() =>
      _DoctorProfileSetupScreenState();
}

class _DoctorProfileSetupScreenState extends State<DoctorProfileSetupScreen> {
  final _formKey = GlobalKey<FormState>();

  // Basic Info Controllers
  final _phoneController = TextEditingController();
  final _licenseController = TextEditingController();
  final _experienceController = TextEditingController();

  // Qualification Controllers
  final _universityController = TextEditingController();
  final _gradYearController = TextEditingController();

  // Practice Controllers
  final _clinicNameController = TextEditingController();
  final _clinicAddressController = TextEditingController();
  final _feeController = TextEditingController();

  // Expertise Controllers
  final _expertiseController = TextEditingController();
  final _diseasesController = TextEditingController();
  final _languagesController = TextEditingController();

  String _gender = 'Male';
  String _selectedSpecialization = 'General';
  String _selectedQualification = 'MBBS';
  bool _onlineConsultation = true;
  File? _profileImage;
  final List<File> _certificates = [];
  final List<String> _certificateNames = [];
  bool _isLoading = false;

  final List<String> _genders = ['Male', 'Female', 'Other'];
  final List<String> _specializations = [
    'General',
    'Cardiologist',
    'Dermatologist',
    'Neurologist',
    'Pediatrician',
    'Psychiatrist',
    'Orthopedic',
    'Optometry',
  ];
  final List<String> _qualifications = ['MBBS', 'MD', 'MS', 'BDS', 'PhD'];

  Future<void> _pickProfileImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() => _profileImage = File(pickedFile.path));
    }
  }

  Future<void> _pickCertificate() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _certificates.add(File(pickedFile.path));
        _certificateNames.add(pickedFile.name);
      });
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      String? photoUrl;
      if (_profileImage != null) {
        final ref = FirebaseStorage.instance
            .ref()
            .child('user_photos')
            .child('${widget.uid}.jpg');
        await ref.putFile(_profileImage!);
        photoUrl = await ref.getDownloadURL();
      }

      List<String> certUrls = [];
      for (int i = 0; i < _certificates.length; i++) {
        final ref = FirebaseStorage.instance
            .ref()
            .child('certificates')
            .child(widget.uid)
            .child(_certificateNames[i]);
        await ref.putFile(_certificates[i]);
        certUrls.add(await ref.getDownloadURL());
      }

      final doctor = DoctorModel(
        uid: widget.uid,
        email: widget.email,
        name: widget.name,
        photoUrl: photoUrl,
        gender: _gender,
        phoneNumber: _phoneController.text.trim(),
        medicalRegistrationNumber: _licenseController.text.trim(),
        specialization: _selectedSpecialization,
        yearsOfExperience: int.tryParse(_experienceController.text.trim()) ?? 0,
        highestQualification: _selectedQualification,
        university: _universityController.text.trim(),
        graduationYear: int.tryParse(_gradYearController.text.trim()) ?? 0,
        certificateUrls: certUrls,
        clinicName: _clinicNameController.text.trim(),
        clinicAddress: _clinicAddressController.text.trim(),
        consultationFee: double.tryParse(_feeController.text.trim()) ?? 0.0,
        onlineConsultationEnabled: _onlineConsultation,
        areasOfExpertise: _expertiseController.text
            .split(',')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList(),
        diseasesTreated: _diseasesController.text
            .split(',')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList(),
        languagesSpoken: _languagesController.text
            .split(',')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList(),
        verificationStatus: VerificationStatus.pending,
      );

      await FirebaseFirestore.instance
          .collection('users')
          .doc(widget.uid)
          .set(doctor.toMap());

      if (mounted) {
        Navigator.pop(context); // Go back after success
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Error saving profile: $e")));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Doctor Profile Setup")),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: GestureDetector(
                        onTap: _pickProfileImage,
                        child: CircleAvatar(
                          radius: 50,
                          backgroundColor: Colors.grey[200],
                          backgroundImage: _profileImage != null
                              ? FileImage(_profileImage!)
                              : null,
                          child: _profileImage == null
                              ? const Icon(
                                  Icons.camera_alt,
                                  size: 40,
                                  color: Colors.grey,
                                )
                              : null,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    _sectionTitle("Basic Information"),
                    DropdownButtonFormField<String>(
                      initialValue: _gender,
                      decoration: const InputDecoration(labelText: "Gender"),
                      items: _genders
                          .map(
                            (g) => DropdownMenuItem(value: g, child: Text(g)),
                          )
                          .toList(),
                      onChanged: (v) => setState(() => _gender = v!),
                    ),
                    TextFormField(
                      controller: _phoneController,
                      decoration: const InputDecoration(
                        labelText: "Phone Number",
                      ),
                      keyboardType: TextInputType.phone,
                      validator: (v) => v!.isEmpty ? "Required" : null,
                    ),
                    TextFormField(
                      controller: _licenseController,
                      decoration: const InputDecoration(
                        labelText: "Medical License ID",
                      ),
                      validator: (v) => v!.isEmpty ? "Required" : null,
                    ),
                    DropdownButtonFormField<String>(
                      initialValue: _selectedSpecialization,
                      decoration: const InputDecoration(
                        labelText: "Specialization",
                      ),
                      items: _specializations
                          .map(
                            (s) => DropdownMenuItem(value: s, child: Text(s)),
                          )
                          .toList(),
                      onChanged: (v) =>
                          setState(() => _selectedSpecialization = v!),
                    ),
                    TextFormField(
                      controller: _experienceController,
                      decoration: const InputDecoration(
                        labelText: "Years of Experience",
                      ),
                      keyboardType: TextInputType.number,
                      validator: (v) => v!.isEmpty ? "Required" : null,
                    ),

                    const SizedBox(height: 24),
                    _sectionTitle("Qualifications"),
                    DropdownButtonFormField<String>(
                      initialValue: _selectedQualification,
                      decoration: const InputDecoration(
                        labelText: "Highest Qualification",
                      ),
                      items: _qualifications
                          .map(
                            (q) => DropdownMenuItem(value: q, child: Text(q)),
                          )
                          .toList(),
                      onChanged: (v) =>
                          setState(() => _selectedQualification = v!),
                    ),
                    TextFormField(
                      controller: _universityController,
                      decoration: const InputDecoration(
                        labelText: "University/College",
                      ),
                      validator: (v) => v!.isEmpty ? "Required" : null,
                    ),
                    TextFormField(
                      controller: _gradYearController,
                      decoration: const InputDecoration(
                        labelText: "Year of Graduation",
                      ),
                      keyboardType: TextInputType.number,
                      validator: (v) => v!.isEmpty ? "Required" : null,
                    ),

                    const SizedBox(height: 24),
                    _sectionTitle("Certificates"),
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _certificates.length,
                      itemBuilder: (context, index) {
                        return ListTile(
                          leading: const Icon(Icons.verified),
                          title: Text(_certificateNames[index]),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete),
                            onPressed: () => setState(() {
                              _certificates.removeAt(index);
                              _certificateNames.removeAt(index);
                            }),
                          ),
                        );
                      },
                    ),
                    OutlinedButton.icon(
                      onPressed: _pickCertificate,
                      icon: const Icon(Icons.add),
                      label: const Text("Upload Certificate"),
                    ),

                    const SizedBox(height: 24),
                    _sectionTitle("Practice Details"),
                    TextFormField(
                      controller: _clinicNameController,
                      decoration: const InputDecoration(
                        labelText: "Clinic/Hospital Name",
                      ),
                      validator: (v) => v!.isEmpty ? "Required" : null,
                    ),
                    TextFormField(
                      controller: _clinicAddressController,
                      decoration: const InputDecoration(
                        labelText: "Clinic Address",
                      ),
                      validator: (v) => v!.isEmpty ? "Required" : null,
                    ),
                    TextFormField(
                      controller: _feeController,
                      decoration: const InputDecoration(
                        labelText: "Consultation Fee",
                      ),
                      keyboardType: TextInputType.number,
                      validator: (v) => v!.isEmpty ? "Required" : null,
                    ),
                    SwitchListTile(
                      title: const Text("Online Consultation Enabled"),
                      value: _onlineConsultation,
                      onChanged: (v) => setState(() => _onlineConsultation = v),
                    ),

                    const SizedBox(height: 24),
                    _sectionTitle("Expertise"),
                    TextFormField(
                      controller: _expertiseController,
                      decoration: const InputDecoration(
                        labelText: "Areas of Expertise (comma separated)",
                      ),
                    ),
                    TextFormField(
                      controller: _diseasesController,
                      decoration: const InputDecoration(
                        labelText: "Diseases Treated (comma separated)",
                      ),
                    ),
                    TextFormField(
                      controller: _languagesController,
                      decoration: const InputDecoration(
                        labelText: "Languages Spoken (comma separated)",
                      ),
                    ),

                    const SizedBox(height: 32),
                    ElevatedButton(
                      onPressed: _saveProfile,
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size.fromHeight(50),
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                      ),
                      child: const Text("Save and Submit for Verification"),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: AppColors.primary,
        ),
      ),
    );
  }
}

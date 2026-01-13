import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import '../../models/patient_model.dart';
import '../../core/constants/app_colors.dart';

class PatientProfileSetupScreen extends StatefulWidget {
  final String uid;
  final String email;
  final String name;

  const PatientProfileSetupScreen({
    super.key,
    required this.uid,
    required this.email,
    required this.name,
  });

  @override
  State<PatientProfileSetupScreen> createState() =>
      _PatientProfileSetupScreenState();
}

class _PatientProfileSetupScreenState extends State<PatientProfileSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  final _countryController = TextEditingController();
  final _stateController = TextEditingController();
  final _cityController = TextEditingController();
  final _streetController = TextEditingController();
  final _emergencyNameController = TextEditingController();
  final _emergencyPhoneController = TextEditingController();
  final _heightController = TextEditingController();
  final _weightController = TextEditingController();
  final _medicationsController = TextEditingController();
  final _surgeriesController = TextEditingController();
  final _disabilitiesController = TextEditingController();
  final _dietController = TextEditingController();
  final _insuranceProviderController = TextEditingController();
  final _policyNumberController = TextEditingController();
  final _coverageController = TextEditingController();

  final List<File> _medicalRecords = [];
  final List<String> _medicalRecordNames = [];

  DateTime? _selectedDate;
  String _gender = 'Male';
  String _bloodGroup = 'A+';
  String _exerciseLevel = 'Medium';
  bool _isSmoking = false;
  bool _isAlcohol = false;
  File? _imageFile;
  bool _isLoading = false;

  final List<String> _genders = ['Male', 'Female', 'Other'];
  final List<String> _bloodGroups = [
    'A+',
    'A-',
    'B+',
    'B-',
    'AB+',
    'AB-',
    'O+',
    'O-',
  ];
  final List<String> _exerciseLevels = ['Low', 'Medium', 'High'];

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() => _imageFile = File(pickedFile.path));
    }
  }

  Future<void> _pickMedicalRecord() async {
    final picker = ImagePicker();
    // In a real app, you might use file_picker for PDFs, but for now we use ImagePicker for images
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _medicalRecords.add(File(pickedFile.path));
        _medicalRecordNames.add(pickedFile.name);
      });
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().subtract(const Duration(days: 365 * 20)),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate() || _selectedDate == null) {
      if (_selectedDate == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Please select Date of Birth")),
        );
      }
      return;
    }

    setState(() => _isLoading = true);

    try {
      String? photoUrl;
      if (_imageFile != null) {
        final ref = FirebaseStorage.instance
            .ref()
            .child('user_photos')
            .child('${widget.uid}.jpg');
        await ref.putFile(_imageFile!);
        photoUrl = await ref.getDownloadURL();
      }

      List<String> recordUrls = [];
      for (int i = 0; i < _medicalRecords.length; i++) {
        final ref = FirebaseStorage.instance
            .ref()
            .child('medical_records')
            .child(widget.uid)
            .child(_medicalRecordNames[i]);
        await ref.putFile(_medicalRecords[i]);
        recordUrls.add(await ref.getDownloadURL());
      }

      final patient = PatientModel(
        uid: widget.uid,
        email: widget.email,
        name: widget.name,
        photoUrl: photoUrl,
        gender: _gender,
        dateOfBirth: _selectedDate!,
        phoneNumber: _phoneController.text.trim(),
        country: _countryController.text.trim(),
        state: _stateController.text.trim(),
        city: _cityController.text.trim(),
        streetAddress: _streetController.text.trim(),
        emergencyContactName: _emergencyNameController.text.trim(),
        emergencyContactPhone: _emergencyPhoneController.text.trim(),
        bloodGroup: _bloodGroup,
        height: double.tryParse(_heightController.text.trim()) ?? 0,
        weight: double.tryParse(_weightController.text.trim()) ?? 0,
        currentMedications: _medicationsController.text.trim(),
        pastSurgeries: _surgeriesController.text.trim(),
        disabilities: _disabilitiesController.text.trim(),
        isSmoking: _isSmoking,
        isAlcohol: _isAlcohol,
        exerciseLevel: _exerciseLevel,
        dietPreference: _dietController.text.trim(),
        medicalReportUrls: recordUrls,
        insuranceProvider: _insuranceProviderController.text.trim(),
        policyNumber: _policyNumberController.text.trim(),
        coverageDetails: _coverageController.text.trim(),
      );

      await FirebaseFirestore.instance
          .collection('users')
          .doc(widget.uid)
          .set(patient.toMap());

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
      appBar: AppBar(title: const Text("Complete Your Profile")),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Profile Photo
                    Center(
                      child: GestureDetector(
                        onTap: _pickImage,
                        child: CircleAvatar(
                          radius: 50,
                          backgroundColor: Colors.grey[200],
                          backgroundImage: _imageFile != null
                              ? FileImage(_imageFile!)
                              : null,
                          child: _imageFile == null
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
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            initialValue: _gender,
                            decoration: const InputDecoration(
                              labelText: "Gender",
                            ),
                            items: _genders
                                .map(
                                  (g) => DropdownMenuItem(
                                    value: g,
                                    child: Text(g),
                                  ),
                                )
                                .toList(),
                            onChanged: (v) => setState(() => _gender = v!),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: InkWell(
                            onTap: () => _selectDate(context),
                            child: InputDecorator(
                              decoration: const InputDecoration(
                                labelText: "Date of Birth",
                              ),
                              child: Text(
                                _selectedDate == null
                                    ? "Select Date"
                                    : "${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}",
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _phoneController,
                      decoration: const InputDecoration(
                        labelText: "Phone Number",
                      ),
                      keyboardType: TextInputType.phone,
                      validator: (v) => v!.isEmpty ? "Required" : null,
                    ),

                    const SizedBox(height: 24),
                    _sectionTitle("Address Details"),
                    TextFormField(
                      controller: _countryController,
                      decoration: const InputDecoration(labelText: "Country"),
                      validator: (v) => v!.isEmpty ? "Required" : null,
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _stateController,
                            decoration: const InputDecoration(
                              labelText: "State",
                            ),
                            validator: (v) => v!.isEmpty ? "Required" : null,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: TextFormField(
                            controller: _cityController,
                            decoration: const InputDecoration(
                              labelText: "City",
                            ),
                            validator: (v) => v!.isEmpty ? "Required" : null,
                          ),
                        ),
                      ],
                    ),
                    TextFormField(
                      controller: _streetController,
                      decoration: const InputDecoration(
                        labelText: "Street Address",
                      ),
                      validator: (v) => v!.isEmpty ? "Required" : null,
                    ),

                    const SizedBox(height: 24),
                    _sectionTitle("Emergency Contact"),
                    TextFormField(
                      controller: _emergencyNameController,
                      decoration: const InputDecoration(labelText: "Name"),
                      validator: (v) => v!.isEmpty ? "Required" : null,
                    ),
                    TextFormField(
                      controller: _emergencyPhoneController,
                      decoration: const InputDecoration(labelText: "Phone"),
                      keyboardType: TextInputType.phone,
                      validator: (v) => v!.isEmpty ? "Required" : null,
                    ),

                    const SizedBox(height: 24),
                    _sectionTitle("Medical Information"),
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            initialValue: _bloodGroup,
                            decoration: const InputDecoration(
                              labelText: "Blood Group",
                            ),
                            items: _bloodGroups
                                .map(
                                  (bg) => DropdownMenuItem(
                                    value: bg,
                                    child: Text(bg),
                                  ),
                                )
                                .toList(),
                            onChanged: (v) => setState(() => _bloodGroup = v!),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: TextFormField(
                            controller: _heightController,
                            decoration: const InputDecoration(
                              labelText: "Height (cm)",
                            ),
                            keyboardType: TextInputType.number,
                            validator: (v) => v!.isEmpty ? "Required" : null,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: TextFormField(
                            controller: _weightController,
                            decoration: const InputDecoration(
                              labelText: "Weight (kg)",
                            ),
                            keyboardType: TextInputType.number,
                            validator: (v) => v!.isEmpty ? "Required" : null,
                          ),
                        ),
                      ],
                    ),
                    TextFormField(
                      controller: _medicationsController,
                      decoration: const InputDecoration(
                        labelText: "Current Medications",
                      ),
                      maxLines: 2,
                    ),
                    TextFormField(
                      controller: _surgeriesController,
                      decoration: const InputDecoration(
                        labelText: "Past Surgeries",
                      ),
                      maxLines: 2,
                    ),
                    TextFormField(
                      controller: _disabilitiesController,
                      decoration: const InputDecoration(
                        labelText: "Disabilities",
                      ),
                    ),

                    const SizedBox(height: 24),
                    _sectionTitle("Lifestyle & Habits"),
                    SwitchListTile(
                      title: const Text("Do you smoke?"),
                      value: _isSmoking,
                      onChanged: (v) => setState(() => _isSmoking = v),
                    ),
                    SwitchListTile(
                      title: const Text("Do you consume alcohol?"),
                      value: _isAlcohol,
                      onChanged: (v) => setState(() => _isAlcohol = v),
                    ),
                    DropdownButtonFormField<String>(
                      initialValue: _exerciseLevel,
                      decoration: const InputDecoration(
                        labelText: "Exercise Level",
                      ),
                      items: _exerciseLevels
                          .map(
                            (el) =>
                                DropdownMenuItem(value: el, child: Text(el)),
                          )
                          .toList(),
                      onChanged: (v) => setState(() => _exerciseLevel = v!),
                    ),
                    TextFormField(
                      controller: _dietController,
                      decoration: const InputDecoration(
                        labelText: "Diet Preference",
                      ),
                    ),

                    const SizedBox(height: 24),
                    _sectionTitle("Medical Records & Documents"),
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _medicalRecords.length,
                      itemBuilder: (context, index) {
                        return ListTile(
                          leading: const Icon(Icons.file_present),
                          title: Text(_medicalRecordNames[index]),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete),
                            onPressed: () {
                              setState(() {
                                _medicalRecords.removeAt(index);
                                _medicalRecordNames.removeAt(index);
                              });
                            },
                          ),
                        );
                      },
                    ),
                    OutlinedButton.icon(
                      onPressed: _pickMedicalRecord,
                      icon: const Icon(Icons.add),
                      label: const Text("Add Medical Report / Image"),
                    ),

                    const SizedBox(height: 24),
                    _sectionTitle("Insurance & Billing"),
                    TextFormField(
                      controller: _insuranceProviderController,
                      decoration: const InputDecoration(
                        labelText: "Insurance Provider",
                      ),
                    ),
                    TextFormField(
                      controller: _policyNumberController,
                      decoration: const InputDecoration(
                        labelText: "Policy Number",
                      ),
                    ),
                    TextFormField(
                      controller: _coverageController,
                      decoration: const InputDecoration(
                        labelText: "Coverage Details",
                      ),
                      maxLines: 2,
                    ),

                    const SizedBox(height: 32),
                    ElevatedButton(
                      onPressed: _saveProfile,
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size.fromHeight(50),
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                      ),
                      child: const Text("Save and Continue"),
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

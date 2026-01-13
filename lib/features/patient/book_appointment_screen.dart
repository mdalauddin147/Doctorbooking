import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/doctor_model.dart';
import '../../providers/auth_provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/services/esewa_service.dart';

class BookAppointmentScreen extends StatefulWidget {
  final DoctorModel doctor;

  const BookAppointmentScreen({super.key, required this.doctor});

  @override
  State<BookAppointmentScreen> createState() => _BookAppointmentScreenState();
}

class _BookAppointmentScreenState extends State<BookAppointmentScreen> {
  DateTime _selectedDate = DateTime.now();
  String? _selectedTime;
  String? _selectedProblem;
  bool _isLoading = false;

  // Payment Method Selection
  String _paymentMethod = 'esewa'; // 'esewa' or 'cash'

  final List<String> _timeSlots = [
    "09:00 AM",
    "10:00 AM",
    "11:00 AM",
    "02:00 PM",
    "03:00 PM",
    "04:00 PM",
  ];

  final List<String> _problems = [
    "General Checkup",
    "Fever",
    "Cough/Flu",
    "Headache",
    "Other",
  ];

  Future<void> _bookAppointment() async {
    if (_selectedTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select a time slot")),
      );
      return;
    }

    debugPrint(
      "Booking for doctor: ${widget.doctor.name}, Fee: ${widget.doctor.consultationFee}",
    );

    // Check if doctor has a consultation fee
    if (widget.doctor.consultationFee > 0) {
      if (_paymentMethod == 'esewa') {
        _initiatePayment();
      } else {
        // Pay at Clinic
        _processBooking(paymentStatus: 'unpaid');
      }
    } else {
      // Free consultation
      _processBooking(paymentStatus: 'unpaid');
    }
  }

  void _initiatePayment() {
    if (_isLoading) return;
    setState(() => _isLoading = true);

    EsewaService.initiatePayment(
      context: context,
      productId:
          "${widget.doctor.uid}_${DateTime.now().millisecondsSinceEpoch}",
      productName: "Consultation with ${widget.doctor.name}",
      amount: widget.doctor.consultationFee.toString(),
      onSuccess: (dynamic result) {
        // Stop loading on success before processing booking (which might show another loading)
        // Actually, _processBooking sets loading again, so we're fine.
        debugPrint("Payment Success: $result");

        String refId = "";
        try {
          // Attempt to parse refId from result
          if (result is Map) {
            refId = result['transactionUuid'] ?? result['refId'] ?? "";
          } else {
            refId = result.toString();
          }
        } catch (e) {
          debugPrint("Error parsing refId: $e");
        }
        _processBooking(paymentRefId: refId);
      },
      onFailure: (errorMessage) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Payment Failed: $errorMessage"),
            backgroundColor: Colors.red,
          ),
        );
      },
    );
  }

  Future<void> _processBooking({
    String? paymentRefId,
    String paymentStatus = 'paid',
  }) async {
    setState(() => _isLoading = true);

    try {
      final user = Provider.of<AuthProvider>(context, listen: false).userModel;

      await FirebaseFirestore.instance.collection('appointments').add({
        'doctorId': widget.doctor.uid,
        'doctorName': widget.doctor.name,
        'patientId': user!.uid,
        'patientName': user.name,
        'date': DateFormat('yyyy-MM-dd').format(_selectedDate),
        'time': _selectedTime,
        'problem': _selectedProblem ?? "General Checkup",
        'status': 'pending',

        'paymentStatus': paymentRefId != null ? 'paid' : paymentStatus,
        'paymentType': _paymentMethod, // Store payment type

        'paymentRefId': paymentRefId,
        'consultationFee': widget.doctor.consultationFee,
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (mounted) {
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text("Success"),
            content: const Text("Appointment booked successfully!"),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(ctx); // Close dialog
                  Navigator.pop(context); // Close booking screen
                  Navigator.pop(context); // Close details screen (optional)
                },
                child: const Text("OK"),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Error: $e")));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Book Appointment")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Date Selection
            const Text(
              "Select Date",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 80,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: 14, // Next 2 weeks
                itemBuilder: (context, index) {
                  final date = DateTime.now().add(Duration(days: index));
                  final isSelected =
                      DateFormat('yyyy-MM-dd').format(date) ==
                      DateFormat('yyyy-MM-dd').format(_selectedDate);

                  return GestureDetector(
                    onTap: () => setState(() => _selectedDate = date),
                    child: Container(
                      width: 60,
                      margin: const EdgeInsets.only(right: 12),
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.primary : Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            DateFormat('dd').format(date),
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: isSelected ? Colors.white : Colors.black,
                            ),
                          ),
                          Text(
                            DateFormat('E').format(date),
                            style: TextStyle(
                              color: isSelected ? Colors.white70 : Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 24),

            // Time Selection
            const Text(
              "Select Time",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: _timeSlots.map((time) {
                final isSelected = _selectedTime == time;
                return ChoiceChip(
                  label: Text(time),
                  selected: isSelected,
                  onSelected: (selected) =>
                      setState(() => _selectedTime = selected ? time : null),
                  selectedColor: AppColors.primary,
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.white : Colors.black,
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),

            // Problem
            const Text(
              "Reason for Visit",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _selectedProblem,
              hint: const Text("Select Problem"),
              items: _problems
                  .map((p) => DropdownMenuItem(value: p, child: Text(p)))
                  .toList(),
              onChanged: (v) => setState(() => _selectedProblem = v),
              decoration: const InputDecoration(border: OutlineInputBorder()),
            ),

            const SizedBox(height: 24),

            // Payment Method Selection (Only if fee > 0)
            if (widget.doctor.consultationFee > 0) ...[
              const Text(
                "Payment Method",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 8),
              Column(
                children: [
                  RadioListTile<String>(
                    title: const Text("Pay Online (eSewa)"),
                    subtitle: const Text("Instant verification"),
                    value: 'esewa',
                    groupValue: _paymentMethod,
                    onChanged: (val) => setState(() => _paymentMethod = val!),
                    activeColor: AppColors.primary,
                  ),
                  RadioListTile<String>(
                    title: const Text("Pay at Clinic"),
                    subtitle: const Text("Pay cash upon arrival"),
                    value: 'cash',
                    groupValue: _paymentMethod,
                    onChanged: (val) => setState(() => _paymentMethod = val!),
                    activeColor: AppColors.primary,
                  ),
                ],
              ),
            ],

            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _bookAppointment,
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text(_getButtonText()),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getButtonText() {
    if (widget.doctor.consultationFee <= 0) return "Confirm Booking";

    if (_paymentMethod == 'esewa') {
      return "Pay NPR ${widget.doctor.consultationFee} & Book";
    } else {
      return "Confirm Booking (Pay later)";
    }
  }
}

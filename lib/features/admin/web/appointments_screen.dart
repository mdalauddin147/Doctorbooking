import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AppointmentsScreen extends StatelessWidget {
  const AppointmentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Appointments Monitoring",
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 24),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('appointments')
                  .orderBy('createdAt', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(child: Text("No appointments found"));
                }

                final appointments = snapshot.data!.docs;

                return SingleChildScrollView(
                  child: SizedBox(
                    width: double.infinity,
                    child: DataTable(
                      columns: const [
                        DataColumn(label: Text("Date")),
                        DataColumn(label: Text("Patient")),
                        DataColumn(label: Text("Doctor")),
                        DataColumn(label: Text("Status")),
                        DataColumn(label: Text("Payment")),
                      ],
                      rows: appointments.map((doc) {
                        final data = doc.data() as Map<String, dynamic>;
                        final date = data['date'] ?? '';
                        final time = data['time'] ?? '';

                        return DataRow(
                          cells: [
                            DataCell(Text("$date at $time")),
                            DataCell(Text(data['patientName'] ?? 'Unknown')),
                            DataCell(Text(data['doctorName'] ?? 'Unknown')),
                            DataCell(
                              Chip(
                                label: Text(
                                  (data['status'] ?? 'pending')
                                      .toString()
                                      .toUpperCase(),
                                ),
                                backgroundColor: _getStatusColor(
                                  data['status'] ?? 'pending',
                                ),
                              ),
                            ),
                            DataCell(Text(data['paymentStatus'] ?? 'unpaid')),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return Colors.green.withValues(alpha: 0.1);
      case 'confirmed':
        return Colors.blue.withValues(alpha: 0.1);
      case 'cancelled':
        return Colors.red.withValues(alpha: 0.1);
      default:
        return Colors.orange.withValues(alpha: 0.1);
    }
  }
}

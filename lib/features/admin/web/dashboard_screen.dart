import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Dashboard Overview",
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 24),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('users')
                  .snapshots(),
              builder: (context, userSnapshot) {
                return StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('appointments')
                      .snapshots(),
                  builder: (context, apptSnapshot) {
                    if (!userSnapshot.hasData || !apptSnapshot.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    final users = userSnapshot.data!.docs;
                    final totalPatients = users
                        .where((u) => u['role'] == 'patient')
                        .length;
                    final totalDoctors = users
                        .where((u) => u['role'] == 'doctor')
                        .length;

                    final appointments = apptSnapshot.data!.docs;
                    final totalAppointments = appointments.length;
                    final revenue = appointments.fold<double>(0, (total, doc) {
                      final data = doc.data() as Map<String, dynamic>;
                      return total + (data['consultationFee'] ?? 0);
                    });

                    return GridView.count(
                      crossAxisCount: 4,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      children: [
                        _buildStatCard(
                          "Total Patients",
                          totalPatients.toString(),
                          Icons.people,
                          Colors.blue,
                        ),
                        _buildStatCard(
                          "Active Doctors",
                          totalDoctors.toString(),
                          Icons.medical_services,
                          Colors.green,
                        ),
                        _buildStatCard(
                          "Appointments",
                          totalAppointments.toString(),
                          Icons.calendar_today,
                          Colors.orange,
                        ),
                        _buildStatCard(
                          "Total Revenue",
                          "NPR ${revenue.toStringAsFixed(0)}",
                          Icons.attach_money,
                          Colors.purple,
                        ),
                      ],
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 48, color: color),
            const SizedBox(height: 16),
            Text(
              value,
              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: const TextStyle(fontSize: 16, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}

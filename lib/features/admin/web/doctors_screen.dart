import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../models/user_model.dart';

class DoctorsScreen extends StatelessWidget {
  const DoctorsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Doctor Verification",
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 24),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('users')
                  .where('role', isEqualTo: 'doctor')
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(child: Text("No doctors found"));
                }

                final doctors = snapshot.data!.docs;

                return SingleChildScrollView(
                  child: SizedBox(
                    width: double.infinity,
                    child: DataTable(
                      columns: const [
                        DataColumn(label: Text("Doctor")),
                        DataColumn(label: Text("Specialization")),
                        DataColumn(label: Text("Status")),
                        DataColumn(label: Text("Actions")),
                      ],
                      rows: doctors.map((doc) {
                        final data = doc.data() as Map<String, dynamic>;
                        final user = UserModel.fromMap(data);
                        // Assuming doctor collection might have specific details, but user table has verification status

                        return DataRow(
                          cells: [
                            DataCell(
                              Row(
                                children: [
                                  CircleAvatar(
                                    backgroundImage: user.photoUrl != null
                                        ? NetworkImage(user.photoUrl!)
                                        : null,
                                    child: user.photoUrl == null
                                        ? const Icon(Icons.person)
                                        : null,
                                  ),
                                  const SizedBox(width: 8),
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(user.name),
                                      Text(
                                        user.email,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const DataCell(
                              Text("N/A"),
                            ), // Fetch from DoctorModel if separate
                            DataCell(
                              Chip(
                                label: Text(
                                  user.isVerified ? "Verified" : "Pending",
                                ),
                                backgroundColor: user.isVerified
                                    ? Colors.green.withValues(alpha: 0.1)
                                    : Colors.orange.withValues(alpha: 0.1),
                                labelStyle: TextStyle(
                                  color: user.isVerified
                                      ? Colors.green
                                      : Colors.orange,
                                ),
                              ),
                            ),
                            DataCell(
                              Row(
                                children: [
                                  if (!user.isVerified)
                                    TextButton(
                                      onPressed: () =>
                                          _updateStatus(user.uid, true),
                                      child: const Text("Approve"),
                                    ),
                                  if (user.isVerified)
                                    TextButton(
                                      onPressed: () =>
                                          _updateStatus(user.uid, false),
                                      child: const Text(
                                        "Revoke",
                                        style: TextStyle(color: Colors.red),
                                      ),
                                    ),
                                ],
                              ),
                            ),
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

  Future<void> _updateStatus(String uid, bool isVerified) async {
    await FirebaseFirestore.instance.collection('users').doc(uid).update({
      'isVerified': isVerified,
      'verificationStatus': isVerified ? 'verified' : 'pending',
    });
  }
}

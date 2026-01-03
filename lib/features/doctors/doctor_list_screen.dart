import 'package:doctor_registration/features/doctors/doctors_details_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'doctors_provider.dart';
import '../dashboard/dashboard_screen.dart';

class DoctorsListScreen extends ConsumerStatefulWidget {
  const DoctorsListScreen({super.key});

  @override
  ConsumerState<DoctorsListScreen> createState() => _DoctorsListScreenState();
}

class _DoctorsListScreenState extends ConsumerState<DoctorsListScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(
      () => ref.read(doctorsListProvider.notifier).fetchDoctors(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final doctorsState = ref.watch(doctorsListProvider);

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: const Color(0xFF1976D2),
        title: const Text(
          'Doctors List',
          style: TextStyle(color: Colors.white),
        ),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: () {
              ref.read(doctorsListProvider.notifier).fetchDoctors();
            },
          ),
        ],
      ),
      body: doctorsState.isLoading
          ? const Center(child: CircularProgressIndicator())
          : doctorsState.error != null
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 48, color: Colors.red),
                  const SizedBox(height: 16),
                  Text(
                    'Error: ${doctorsState.error}',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      ref.read(doctorsListProvider.notifier).fetchDoctors();
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            )
          : doctorsState.doctors.isEmpty
          ? const Center(
              child: Text(
                'No doctors registered yet',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: doctorsState.doctors.length,
              itemBuilder: (context, index) {
                final doctor = doctorsState.doctors[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              DoctorDetailScreen(doctorId: doctor.id),
                        ),
                      );
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                backgroundColor: const Color(0xFF1976D2),
                                radius: 30,
                                child: Text(
                                  doctor.name.isNotEmpty
                                      ? doctor.name[0].toUpperCase()
                                      : 'D',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      doctor.name,
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black87,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      doctor.email,
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Colors.grey[600],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Icon(
                                Icons.chevron_right,
                                color: Colors.grey[400],
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          const Divider(),
                          const SizedBox(height: 8),
                          _buildInfoRow(Icons.badge, 'ID', doctor.id),
                          const SizedBox(height: 8),
                          _buildInfoRow(
                            Icons.person,
                            'Gender',
                            doctor.genderDisplay,
                          ),
                          const SizedBox(height: 8),
                          _buildInfoRow(Icons.phone, 'Phone', doctor.phoneNo),
                          if (doctor.practisingFromMonth != null &&
                              doctor.practisingFromYear != null) ...[
                            const SizedBox(height: 8),
                            _buildInfoRow(
                              Icons.calendar_today,
                              'Practising From',
                              doctor.practisingFrom,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: doctorsState.doctors.isNotEmpty
          ? FloatingActionButton.extended(
              onPressed: () {
                if (doctorsState.doctors.isNotEmpty) {
                  ref
                      .read(selectedDoctorProvider.notifier)
                      .setDoctor(doctorsState.doctors.first);
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const DashboardScreen()),
                  );
                }
              },
              backgroundColor: const Color(0xFF1976D2),
              icon: const Icon(Icons.dashboard, color: Colors.white),
              label: const Text(
                'Go to Dashboard',
                style: TextStyle(color: Colors.white),
              ),
            )
          : null,
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.grey[600]),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey[600],
            fontWeight: FontWeight.w500,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontSize: 14, color: Colors.black87),
          ),
        ),
      ],
    );
  }
}

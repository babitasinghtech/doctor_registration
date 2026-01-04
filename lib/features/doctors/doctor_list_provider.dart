import 'package:doctor_registration/core/api/api_url.dart';
import 'package:doctor_registration/features/doctors/doctors_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/api/api_client.dart';

final doctorsListProvider =
    StateNotifierProvider<DoctorsListNotifier, DoctorsListState>((ref) {
      return DoctorsListNotifier();
    });

final selectedDoctorProvider =
    StateNotifierProvider<SelectedDoctorNotifier, DoctorDetailState>((ref) {
      return SelectedDoctorNotifier();
    });

class DoctorsListState {
  final bool isLoading;
  final String? error;
  final List<DoctorModel> doctors;

  DoctorsListState({
    this.isLoading = false,
    this.error,
    this.doctors = const [],
  });

  DoctorsListState copyWith({
    bool? isLoading,
    String? error,
    List<DoctorModel>? doctors,
  }) {
    return DoctorsListState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      doctors: doctors ?? this.doctors,
    );
  }
}

class DoctorDetailState {
  final bool isLoading;
  final String? error;
  final DoctorModel? doctor;

  DoctorDetailState({this.isLoading = false, this.error, this.doctor});

  DoctorDetailState copyWith({
    bool? isLoading,
    String? error,
    DoctorModel? doctor,
  }) {
    return DoctorDetailState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      doctor: doctor ?? this.doctor,
    );
  }
}

class DoctorsListNotifier extends StateNotifier<DoctorsListState> {
  DoctorsListNotifier() : super(DoctorsListState());

  Future<void> fetchDoctors() async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final result = await ApiClient.get(url: ApiUrls.doctorsList);

      if (result['success'] == true) {
        final data = result['data'];
        final results = data['d']?['results'] as List<dynamic>? ?? [];

        final doctors = results
            .map((json) => DoctorModel.fromJson(json as Map<String, dynamic>))
            .toList();

        state = state.copyWith(isLoading: false, doctors: doctors, error: null);
      } else {
        state = state.copyWith(
          isLoading: false,
          error: result['error'] ?? 'Failed to fetch doctors',
        );
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }
}

class SelectedDoctorNotifier extends StateNotifier<DoctorDetailState> {
  SelectedDoctorNotifier() : super(DoctorDetailState());

  Future<void> fetchDoctorDetail(String guid) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final result = await ApiClient.get(url: ApiUrls.doctorDetail(guid));

      if (result['success'] == true) {
        final data = result['data']['d'];
        final doctor = DoctorModel.fromJson(data as Map<String, dynamic>);

        state = state.copyWith(isLoading: false, doctor: doctor, error: null);
      } else {
        state = state.copyWith(
          isLoading: false,
          error: result['error'] ?? 'Failed to fetch doctor details',
        );
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  void setDoctor(DoctorModel doctor) {
    state = state.copyWith(doctor: doctor, error: null);
  }
}

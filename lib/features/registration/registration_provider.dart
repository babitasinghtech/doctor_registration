import 'package:doctor_registration/core/api/api_url.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/api/api_client.dart';
import 'registration_model.dart';

final registrationProvider =
    StateNotifierProvider<RegistrationNotifier, RegistrationState>((ref) {
      return RegistrationNotifier();
    });

class RegistrationState {
  final bool isLoading;
  final String? error;
  final RegistrationResponse? response;

  RegistrationState({this.isLoading = false, this.error, this.response});

  RegistrationState copyWith({
    bool? isLoading,
    String? error,
    RegistrationResponse? response,
  }) {
    return RegistrationState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      response: response ?? this.response,
    );
  }
}

class RegistrationNotifier extends StateNotifier<RegistrationState> {
  RegistrationNotifier() : super(RegistrationState());

  Future<bool> registerDoctor(RegistrationModel model) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final result = await ApiClient.post(
        url: ApiUrls.registration,
        body: model.toJson(),
      );

      if (result['success'] == true) {
        final response = RegistrationResponse.fromJson(result['data']);
        state = state.copyWith(
          isLoading: false,
          response: response,
          error: null,
        );
        return true;
      } else {
        state = state.copyWith(
          isLoading: false,
          error: result['error'] ?? 'Registration failed',
        );
        return false;
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }

  void clearError() {
    state = state.copyWith(error: null);
  }
}

import 'package:flutter_bloc/flutter_bloc.dart';
import 'user_event.dart';
import 'user_state.dart';
import '../services/api_service.dart'; // API Service

class UserBloc extends Bloc<UserEvent, UserState> {
  final ApiService apiService;

  UserBloc(this.apiService) : super(UserInitial()) {
    on<LoadUsers>((event, emit) async {
      emit(UserLoading()); // Show loading indicator

      try {
        final users = await apiService.fetchUsers(); // Fetch from API
        emit(UserLoaded(users)); // Send data to UI
      } catch (e) {
        emit(UserError(e.toString())); // Handle errors
      }
    });
  }
}

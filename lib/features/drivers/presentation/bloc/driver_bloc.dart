import 'package:flutter_bloc/flutter_bloc.dart';
import 'driver_event.dart';
import 'driver_state.dart';
import 'driver_logic.dart';

class DriverBloc extends Bloc<DriverEvent, DriverState> {
  DriverBloc(this._logic) : super(const DriverState()) {
    on<DriversRequested>(_load);
    on<DriverCreateRequested>(_create);
    on<DriverFieldChanged>((event, emit) { final errors = Map<String, String>.from(state.fieldErrors)..remove(event.field); emit(state.copyWith(fieldErrors: errors)); });
    on<DriverStatusUpdateRequested>(_status);
  }
  final DriverLogic _logic;

  Future<void> _load(DriversRequested event, Emitter<DriverState> emit) async {
    emit(state.copyWith(status: DriverViewStatus.loading, clearError: true));
    try {
      final items = await _logic.load();
      emit(state.copyWith(status: DriverViewStatus.success, items: items, clearError: true));
    } catch (error) {
      emit(state.copyWith(status: DriverViewStatus.failure, errorMessage: _logic.errorMessage(error)));
    }
  }

  Future<void> _create(DriverCreateRequested event, Emitter<DriverState> emit) async {
    emit(state.copyWith(saving: true, clearError: true, clearAction: true, fieldErrors: const {}));
    try {
      final item = await _logic.create(event.payload);
      emit(state.copyWith(saving: false, items: [...state.items, item], actionMessage: 'Driver added successfully.'));
    } catch (error) {
      emit(state.copyWith(saving: false, errorMessage: _logic.errorMessage(error), fieldErrors: _logic.fieldErrors(error)));
    }
  }

  Future<void> _status(DriverStatusUpdateRequested event, Emitter<DriverState> emit) async {
    try {
      await _logic.updateStatus(event.id, event.status);
      add(const DriversRequested());
    } catch (error) {
      emit(state.copyWith(status: DriverViewStatus.failure, errorMessage: _logic.errorMessage(error)));
    }
  }
}

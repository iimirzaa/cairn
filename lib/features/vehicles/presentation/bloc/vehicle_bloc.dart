import 'package:flutter_bloc/flutter_bloc.dart';
import 'vehicle_event.dart';
import 'vehicle_state.dart';
import 'vehicle_logic.dart';

class VehicleBloc extends Bloc<VehicleEvent, VehicleState> {
  VehicleBloc(this._logic) : super(const VehicleState()) {
    on<VehiclesRequested>(_load);
    on<VehicleCreateRequested>(_create);
    on<VehicleFieldChanged>((event, emit) { final errors = Map<String, String>.from(state.fieldErrors)..remove(event.field); emit(state.copyWith(fieldErrors: errors)); });
    on<VehicleStatusUpdateRequested>(_status);
  }
  final VehicleLogic _logic;

  Future<void> _load(VehiclesRequested event, Emitter<VehicleState> emit) async {
    emit(state.copyWith(status: VehicleViewStatus.loading, clearError: true));
    try {
      final items = await _logic.load();
      emit(state.copyWith(status: VehicleViewStatus.success, items: items, clearError: true));
    } catch (error) {
      emit(state.copyWith(status: VehicleViewStatus.failure, errorMessage: _logic.errorMessage(error)));
    }
  }

  Future<void> _create(VehicleCreateRequested event, Emitter<VehicleState> emit) async {
    emit(state.copyWith(saving: true, clearError: true, clearAction: true, fieldErrors: const {}));
    try {
      final item = await _logic.create(event.payload);
      emit(state.copyWith(saving: false, items: [...state.items, item], actionMessage: 'Vehicle added successfully.'));
    } catch (error) {
      emit(state.copyWith(saving: false, errorMessage: _logic.errorMessage(error), fieldErrors: _logic.fieldErrors(error)));
    }
  }

  Future<void> _status(VehicleStatusUpdateRequested event, Emitter<VehicleState> emit) async {
    try {
      await _logic.updateStatus(event.id, event.status);
      add(const VehiclesRequested());
    } catch (error) {
      emit(state.copyWith(status: VehicleViewStatus.failure, errorMessage: _logic.errorMessage(error)));
    }
  }
}

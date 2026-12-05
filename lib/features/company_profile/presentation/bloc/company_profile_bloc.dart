import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/company_profile.dart';
import 'company_profile_event.dart';
import 'company_profile_state.dart';
import 'company_profile_logic.dart';

export 'company_profile_event.dart';
export 'company_profile_state.dart';

class CompanyProfileBloc extends Bloc<CompanyProfileEvent, CompanyProfileState> {
  CompanyProfileBloc(this._logic)
      : super(const CompanyProfileState(CompanyProfileStatus.initial)) {
    on<CompanyProfileCheckRequested>(_onCheck);
    on<CompanyProfileDetailsRequested>(_onDetails);
    on<CompanyProfileSubmitted>(_onSubmit);
  }

  final CompanyProfileLogic _logic;

  Future<void> _onCheck(
    CompanyProfileCheckRequested event,
    Emitter<CompanyProfileState> emit,
  ) async {
    emit(const CompanyProfileState(CompanyProfileStatus.loading));
    try {
      final complete = await _logic.isComplete();
      emit(CompanyProfileState(
        complete ? CompanyProfileStatus.complete : CompanyProfileStatus.needsSetup,
      ));
    } catch (error) {
      emit(CompanyProfileState(
        CompanyProfileStatus.failure,
        message: _logic.message(error),
      ));
    }
  }

  Future<void> _onDetails(
    CompanyProfileDetailsRequested event,
    Emitter<CompanyProfileState> emit,
  ) async {
    emit(const CompanyProfileState(CompanyProfileStatus.loading));
    try {
      final profile = await _logic.load();
      emit(CompanyProfileState(
        profile == null ? CompanyProfileStatus.needsSetup : CompanyProfileStatus.complete,
        profile: profile,
      ));
    } catch (error) {
      emit(CompanyProfileState(
        CompanyProfileStatus.failure,
        message: _logic.message(error),
      ));
    }
  }

  Future<void> _onSubmit(
    CompanyProfileSubmitted event,
    Emitter<CompanyProfileState> emit,
  ) async {
    emit(const CompanyProfileState(CompanyProfileStatus.submitting));
    try {
      await _logic.save(event.profile);
      emit(CompanyProfileState(
        CompanyProfileStatus.complete,
        profile: event.profile,
      ));
    } catch (error) {
      emit(CompanyProfileState(
        CompanyProfileStatus.failure,
        message: _logic.message(error),
        fieldErrors: _logic.fieldErrors(error),
      ));
    }
  }
}

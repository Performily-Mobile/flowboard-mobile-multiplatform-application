import 'package:flowboard/core/network/api_exception.dart';
import 'package:flowboard/core/viewmodel/view_model.dart';
import 'package:flowboard/features/wellbeing/application/usecase/create_office_use_case.dart';
import 'package:flowboard/features/wellbeing/domain/entity/office.dart';
import 'package:flowboard/features/wellbeing/presentation/state/new_office_ui_state.dart';
import 'package:flowboard/features/wellbeing/presentation/viewmodel/wellbeing_error_messages.dart';

/// View model of the new space form.
///
/// The texts are cut to the maximum lengths the backend validates.
class NewOfficeViewModel extends ViewModel<NewOfficeUiState> {
  /// Creates the view model.
  NewOfficeViewModel({required this.createOffice}) : super(const NewOfficeUiState());

  final CreateOfficeUseCase createOffice;

  static const int _maxName = 80;
  static const int _maxAddress = 150;
  static const int _maxFloor = 30;
  static const int _maxReference = 150;

  /// Changes the name.
  void onNameChange(String value) =>
      update((NewOfficeUiState s) => s.copyWith(name: _cut(value, _maxName), nameError: null, errorMessage: null));

  /// Changes the area.
  void onAreaChange(String value) => update((NewOfficeUiState s) => s.copyWith(area: value));

  /// Changes the address.
  void onAddressChange(String value) =>
      update((NewOfficeUiState s) => s.copyWith(address: _cut(value, _maxAddress), addressError: null));

  /// Changes the floor.
  void onFloorChange(String value) =>
      update((NewOfficeUiState s) => s.copyWith(floor: _cut(value, _maxFloor), floorError: null));

  /// Changes the reference.
  void onReferenceChange(String value) =>
      update((NewOfficeUiState s) => s.copyWith(reference: _cut(value, _maxReference)));

  /// Validates the form and creates the space.
  ///
  /// A repeated name is shown on the name field itself.
  Future<void> submit() async {
    final NewOfficeUiState form = state;
    if (form.isSubmitting) return;
    final String? nameError = form.name.trim().isEmpty ? 'Ingresa el nombre del espacio.' : null;
    final String? addressError = form.address.trim().isEmpty ? 'Ingresa la dirección.' : null;
    final String? floorError = form.floor.trim().isEmpty ? 'Ingresa el piso.' : null;
    if (nameError != null || addressError != null || floorError != null) {
      update((NewOfficeUiState s) =>
          s.copyWith(nameError: nameError, addressError: addressError, floorError: floorError));
      return;
    }
    update((NewOfficeUiState s) => s.copyWith(isSubmitting: true, errorMessage: null));
    try {
      final Office office = await createOffice.execute(
        name: form.name,
        area: form.area,
        address: form.address,
        floor: form.floor,
        reference: form.reference,
      );
      update((NewOfficeUiState s) => s.copyWith(isSubmitting: false, createdOfficeId: office.id));
    } catch (error) {
      final String message = wellbeingErrorMessage(error, fallback: 'No se pudo crear el espacio.');
      final bool conflict = error is ApiException && error.code == 'OFFICE_CONFLICT';
      update((NewOfficeUiState s) => conflict
          ? s.copyWith(isSubmitting: false, nameError: message)
          : s.copyWith(isSubmitting: false, errorMessage: message));
    }
  }

  static String _cut(String value, int max) => value.length <= max ? value : value.substring(0, max);
}

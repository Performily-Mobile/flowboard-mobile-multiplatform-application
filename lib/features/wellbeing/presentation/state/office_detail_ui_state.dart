import 'package:flowboard/features/wellbeing/domain/entity/device.dart';
import 'package:flowboard/features/wellbeing/domain/entity/office_status.dart';

const Object _keep = Object();

/// Form of the "Vincular dispositivo" sheet.
///
/// [inventoryError] is shown instead of the empty inventory message when the inventory failed.
class LinkDeviceForm {
  /// Creates the form.
  const LinkDeviceForm({
    this.code = '',
    this.codeError,
    this.inventory = const <Device>[],
    this.isLoadingInventory = false,
    this.isLinking = false,
    this.inventoryError,
  });

  final String code;
  final String? codeError;
  final List<Device> inventory;
  final bool isLoadingInventory;
  final bool isLinking;
  final String? inventoryError;

  /// Copy with the given values replaced.
  LinkDeviceForm copyWith({
    String? code,
    Object? codeError = _keep,
    List<Device>? inventory,
    bool? isLoadingInventory,
    bool? isLinking,
    Object? inventoryError = _keep,
  }) {
    return LinkDeviceForm(
      code: code ?? this.code,
      codeError: identical(codeError, _keep) ? this.codeError : codeError as String?,
      inventory: inventory ?? this.inventory,
      isLoadingInventory: isLoadingInventory ?? this.isLoadingInventory,
      isLinking: isLinking ?? this.isLinking,
      inventoryError: identical(inventoryError, _keep) ? this.inventoryError : inventoryError as String?,
    );
  }
}

/// State of the indicators of a space and the management of its devices.
///
/// [errorMessage] with a [status] on screen means the data shown is stale, and [snackbarMessage]
/// is shown once by the screen and then cleared.
class OfficeDetailUiState {
  /// Creates the state.
  const OfficeDetailUiState({
    this.officeId,
    this.isLoading = false,
    this.status,
    this.errorMessage,
    this.isLinkSheetVisible = false,
    this.linkForm = const LinkDeviceForm(),
    this.deviceToUnlink,
    this.isUnlinking = false,
    this.snackbarMessage,
  });

  final int? officeId;
  final bool isLoading;
  final OfficeStatus? status;
  final String? errorMessage;
  final bool isLinkSheetVisible;
  final LinkDeviceForm linkForm;
  final Device? deviceToUnlink;
  final bool isUnlinking;
  final String? snackbarMessage;

  /// Copy with the given values replaced.
  OfficeDetailUiState copyWith({
    Object? officeId = _keep,
    bool? isLoading,
    Object? status = _keep,
    Object? errorMessage = _keep,
    bool? isLinkSheetVisible,
    LinkDeviceForm? linkForm,
    Object? deviceToUnlink = _keep,
    bool? isUnlinking,
    Object? snackbarMessage = _keep,
  }) {
    return OfficeDetailUiState(
      officeId: identical(officeId, _keep) ? this.officeId : officeId as int?,
      isLoading: isLoading ?? this.isLoading,
      status: identical(status, _keep) ? this.status : status as OfficeStatus?,
      errorMessage: identical(errorMessage, _keep) ? this.errorMessage : errorMessage as String?,
      isLinkSheetVisible: isLinkSheetVisible ?? this.isLinkSheetVisible,
      linkForm: linkForm ?? this.linkForm,
      deviceToUnlink: identical(deviceToUnlink, _keep) ? this.deviceToUnlink : deviceToUnlink as Device?,
      isUnlinking: isUnlinking ?? this.isUnlinking,
      snackbarMessage: identical(snackbarMessage, _keep) ? this.snackbarMessage : snackbarMessage as String?,
    );
  }
}

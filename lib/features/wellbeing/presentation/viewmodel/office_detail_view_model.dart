import 'package:flowboard/core/viewmodel/view_model.dart';
import 'package:flowboard/features/wellbeing/application/usecase/get_inventory_devices_use_case.dart';
import 'package:flowboard/features/wellbeing/application/usecase/get_office_status_use_case.dart';
import 'package:flowboard/features/wellbeing/application/usecase/link_device_use_case.dart';
import 'package:flowboard/features/wellbeing/application/usecase/unlink_device_use_case.dart';
import 'package:flowboard/features/wellbeing/domain/entity/device.dart';
import 'package:flowboard/features/wellbeing/domain/entity/office_status.dart';
import 'package:flowboard/features/wellbeing/presentation/state/office_detail_ui_state.dart';
import 'package:flowboard/features/wellbeing/presentation/viewmodel/wellbeing_error_messages.dart';

/// View model of the indicators of a space and of its devices: link and unlink.
class OfficeDetailViewModel extends ViewModel<OfficeDetailUiState> {
  /// Creates the view model.
  OfficeDetailViewModel({
    required this.getOfficeStatus,
    required this.getInventoryDevices,
    required this.linkDevice,
    required this.unlinkDevice,
  }) : super(const OfficeDetailUiState());

  final GetOfficeStatusUseCase getOfficeStatus;
  final GetInventoryDevicesUseCase getInventoryDevices;
  final LinkDeviceUseCase linkDevice;
  final UnlinkDeviceUseCase unlinkDevice;
  int _refreshRequest = 0;
  int _inventoryRequest = 0;

  /// Loads the status of [officeId].
  ///
  /// Reloads of the same space keep what is on screen, a previous error included, so the
  /// periodic refresh never turns the screen into a spinner.
  Future<void> load(int officeId) {
    if (state.officeId != officeId) {
      update((OfficeDetailUiState s) => OfficeDetailUiState(officeId: officeId, isLoading: true));
    }
    return _refresh();
  }

  /// Reloads after the user taps "Reintentar".
  Future<void> retry() {
    update((OfficeDetailUiState s) => s.copyWith(isLoading: s.status == null, errorMessage: null));
    return _refresh();
  }

  /// Requests the status; only the answer of the latest request is applied.
  Future<void> _refresh() async {
    final int? officeId = state.officeId;
    if (officeId == null) return;
    final int request = ++_refreshRequest;
    try {
      final OfficeStatus status = await getOfficeStatus.execute(officeId);
      if (request != _refreshRequest) return;
      update((OfficeDetailUiState s) => s.copyWith(isLoading: false, status: status, errorMessage: null));
    } catch (error) {
      if (request != _refreshRequest) return;
      update((OfficeDetailUiState s) => s.copyWith(
            isLoading: false,
            errorMessage: wellbeingErrorMessage(error, fallback: 'No se pudo cargar el espacio.'),
          ));
    }
  }

  /// Opens the link sheet and loads the inventory, reporting a failure instead of an empty list.
  Future<void> showLinkSheet() async {
    final int request = ++_inventoryRequest;
    update((OfficeDetailUiState s) =>
        s.copyWith(isLinkSheetVisible: true, linkForm: const LinkDeviceForm(isLoadingInventory: true)));
    try {
      final List<Device> inventory = await getInventoryDevices.execute();
      if (request != _inventoryRequest) return;
      update((OfficeDetailUiState s) => s.copyWith(
            linkForm: s.linkForm.copyWith(inventory: inventory, isLoadingInventory: false, inventoryError: null),
          ));
    } catch (error) {
      if (request != _inventoryRequest) return;
      update((OfficeDetailUiState s) => s.copyWith(
            linkForm: s.linkForm.copyWith(
              inventory: const <Device>[],
              isLoadingInventory: false,
              inventoryError: wellbeingErrorMessage(error, fallback: 'No se pudo cargar el inventario.'),
            ),
          ));
    }
  }

  /// Closes the link sheet and ignores the pending inventory answer.
  void dismissLinkSheet() {
    _inventoryRequest++;
    update((OfficeDetailUiState s) => s.copyWith(isLinkSheetVisible: false));
  }

  /// Changes the typed code, always in capitals.
  void onLinkCodeChange(String value) => update((OfficeDetailUiState s) =>
      s.copyWith(linkForm: s.linkForm.copyWith(code: value.toUpperCase(), codeError: null)));

  /// Links the typed device; ignored while another link request is running.
  Future<void> link() async {
    final int? officeId = state.officeId;
    if (officeId == null || state.linkForm.isLinking) return;
    final String code = state.linkForm.code;
    update((OfficeDetailUiState s) => s.copyWith(linkForm: s.linkForm.copyWith(isLinking: true, codeError: null)));
    try {
      final Device device = await linkDevice.execute(officeId, code);
      update((OfficeDetailUiState s) => s.copyWith(
            isLinkSheetVisible: false,
            linkForm: const LinkDeviceForm(),
            snackbarMessage: 'Dispositivo ${device.code} vinculado.',
          ));
      await _refresh();
    } catch (error) {
      update((OfficeDetailUiState s) => s.copyWith(
            linkForm: s.linkForm.copyWith(
              isLinking: false,
              codeError: wellbeingErrorMessage(error, fallback: 'No se pudo vincular el dispositivo.'),
            ),
          ));
    }
  }

  /// Asks for confirmation before unlinking [device].
  void requestUnlink(Device device) => update((OfficeDetailUiState s) => s.copyWith(deviceToUnlink: device));

  /// Closes the unlink confirmation.
  void dismissUnlink() {
    if (state.isUnlinking) return;
    update((OfficeDetailUiState s) => s.copyWith(deviceToUnlink: null));
  }

  /// Unlinks the selected device; ignored while another unlink request is running.
  Future<void> confirmUnlink() async {
    final int? officeId = state.officeId;
    final Device? device = state.deviceToUnlink;
    if (officeId == null || device == null || state.isUnlinking) return;
    update((OfficeDetailUiState s) => s.copyWith(isUnlinking: true));
    try {
      await unlinkDevice.execute(officeId, device.code);
      update((OfficeDetailUiState s) => s.copyWith(
            isUnlinking: false,
            deviceToUnlink: null,
            snackbarMessage: 'Dispositivo ${device.code} desvinculado. Volvió al inventario.',
          ));
      await _refresh();
    } catch (error) {
      update((OfficeDetailUiState s) => s.copyWith(
            isUnlinking: false,
            deviceToUnlink: null,
            snackbarMessage: wellbeingErrorMessage(error, fallback: 'No se pudo desvincular el dispositivo.'),
          ));
    }
  }

  /// Clears the message once the screen showed it.
  void onSnackbarShown() => update((OfficeDetailUiState s) => s.copyWith(snackbarMessage: null));
}

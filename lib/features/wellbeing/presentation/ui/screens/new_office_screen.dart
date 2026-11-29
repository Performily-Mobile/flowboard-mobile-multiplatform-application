import 'package:flutter/material.dart';
import 'package:flowboard/core/designsystem/component/flowboard_bottom_action_bar.dart';
import 'package:flowboard/core/designsystem/component/flowboard_top_bar.dart';
import 'package:flowboard/core/designsystem/theme/app_spacing.dart';
import 'package:flowboard/core/di/injection.dart';
import 'package:flowboard/features/wellbeing/presentation/state/new_office_ui_state.dart';
import 'package:flowboard/features/wellbeing/presentation/ui/components/wellbeing_fields.dart';
import 'package:flowboard/features/wellbeing/presentation/viewmodel/new_office_view_model.dart';

/// Full-screen form to register a space; it closes with the id of the new space.
class NewOfficeScreen extends StatefulWidget {
  /// Creates the screen.
  const NewOfficeScreen({super.key});

  @override
  State<NewOfficeScreen> createState() => _NewOfficeScreenState();
}

class _NewOfficeScreenState extends State<NewOfficeScreen> {
  late final NewOfficeViewModel _viewModel = getIt<NewOfficeViewModel>();
  bool _closed = false;

  @override
  void initState() {
    super.initState();
    _viewModel.addListener(_onStateChanged);
  }

  @override
  void dispose() {
    _viewModel.removeListener(_onStateChanged);
    _viewModel.dispose();
    super.dispose();
  }

  void _onStateChanged() {
    final int? officeId = _viewModel.state.createdOfficeId;
    if (!mounted || _closed || officeId == null) return;
    _closed = true;
    Navigator.of(context).pop(officeId);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _viewModel,
      builder: (BuildContext context, Widget? child) {
        final NewOfficeUiState state = _viewModel.state;
        final ThemeData theme = Theme.of(context);
        final String? error = state.errorMessage;
        return Scaffold(
          bottomNavigationBar: FlowboardBottomActionBar(
            children: <Widget>[
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    if (error != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.s),
                        child: Semantics(
                          liveRegion: true,
                          child: Text(error, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error)),
                        ),
                      ),
                    FilledButton(
                      onPressed: state.canSubmit ? _viewModel.submit : null,
                      child: state.isSubmitting
                          ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                          : const Text('Crear espacio'),
                    ),
                  ],
                ),
              ),
            ],
          ),
          body: Column(
            children: <Widget>[
              FlowboardTopBar(title: 'Nuevo espacio', onClose: () => Navigator.of(context).maybePop()),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.screenHorizontal,
                    AppSpacing.s,
                    AppSpacing.screenHorizontal,
                    AppSpacing.xl,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: AppSpacing.l,
                    children: <Widget>[
                      WellbeingTextField(
                        label: 'Nombre del espacio',
                        hint: 'Ej. Oficina Lima Centro',
                        value: state.name,
                        onValueChange: _viewModel.onNameChange,
                        error: state.nameError,
                      ),
                      WellbeingSelectField(
                        label: 'Área (opcional)',
                        options: officeAreaOptions,
                        selected: state.area,
                        onSelect: _viewModel.onAreaChange,
                      ),
                      WellbeingTextField(
                        label: 'Dirección',
                        value: state.address,
                        onValueChange: _viewModel.onAddressChange,
                        error: state.addressError,
                        keyboardType: TextInputType.streetAddress,
                      ),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: AppSpacing.m,
                        children: <Widget>[
                          Expanded(
                            child: WellbeingTextField(
                              label: 'Piso',
                              value: state.floor,
                              onValueChange: _viewModel.onFloorChange,
                              error: state.floorError,
                            ),
                          ),
                          Expanded(
                            flex: 2,
                            child: WellbeingTextField(
                              label: 'Referencia (opcional)',
                              value: state.reference,
                              onValueChange: _viewModel.onReferenceChange,
                              textInputAction: TextInputAction.done,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        'Después de crearlo podrás vincular los dispositivos de medición.',
                        style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

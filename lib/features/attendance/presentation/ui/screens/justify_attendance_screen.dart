import 'package:flutter/material.dart';
import 'package:flowboard/core/designsystem/component/flowboard_bottom_action_bar.dart';
import 'package:flowboard/core/designsystem/component/flowboard_top_bar.dart';
import 'package:flowboard/core/designsystem/component/glass_card.dart';
import 'package:flowboard/core/designsystem/icon/flowboard_icons.dart';
import 'package:flowboard/core/designsystem/theme/app_spacing.dart';
import 'package:flowboard/core/di/injection.dart';
import 'package:flowboard/features/attendance/application/usecase/justify_attendance_use_case.dart';
import 'package:flowboard/features/attendance/domain/entity/attendance_record.dart';
import 'package:flowboard/features/attendance/presentation/state/attendance_filters.dart';
import 'package:flowboard/features/attendance/presentation/state/justify_attendance_ui_state.dart';
import 'package:flowboard/features/attendance/presentation/ui/components/attendance_colors.dart';
import 'package:flowboard/features/attendance/presentation/ui/components/attendance_common.dart';
import 'package:flowboard/features/attendance/presentation/ui/components/attendance_fields.dart';
import 'package:flowboard/features/attendance/presentation/ui/components/attendance_formatters.dart';
import 'package:flowboard/features/attendance/presentation/viewmodel/justify_attendance_view_model.dart';
import 'package:flowboard/features/request/presentation/state/picked_attachment.dart';
import 'package:flowboard/features/request/presentation/ui/components/request_attachments.dart';

/// Form to justify a late, absent or incomplete day: kind (chips), reason and an optional file with
/// the evidence (PDF, JPG or PNG), as in the native app. It closes with the message for the
/// previous screen.
class JustifyAttendanceScreen extends StatefulWidget {
  /// Creates the screen for [record].
  const JustifyAttendanceScreen({super.key, required this.record});

  final AttendanceRecord record;

  @override
  State<JustifyAttendanceScreen> createState() => _JustifyAttendanceScreenState();
}

class _JustifyAttendanceScreenState extends State<JustifyAttendanceScreen> {
  late final JustifyAttendanceViewModel _viewModel = getIt<JustifyAttendanceViewModel>();
  bool _closed = false;

  @override
  void initState() {
    super.initState();
    _viewModel.addListener(_onStateChanged);
    _viewModel.start(widget.record);
  }

  @override
  void dispose() {
    _viewModel.removeListener(_onStateChanged);
    _viewModel.dispose();
    super.dispose();
  }

  void _onStateChanged() {
    if (!mounted || _closed) return;
    final String? result = _viewModel.state.resultMessage;
    if (result != null) {
      _closed = true;
      Navigator.of(context).pop(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _viewModel,
      builder: (BuildContext context, Widget? child) {
        final JustifyAttendanceUiState state = _viewModel.state;
        final String? errorMessage = state.errorMessage;
        return Scaffold(
          bottomNavigationBar: FlowboardBottomActionBar(
            children: <Widget>[
              Expanded(
                child: FilledButton(
                  onPressed: state.canSave ? _viewModel.save : null,
                  child: state.isSaving ? const AttendanceButtonProgress() : const Text('Enviar justificación'),
                ),
              ),
            ],
          ),
          body: Column(
            children: <Widget>[
              FlowboardTopBar(title: 'Justificar asistencia', onClose: () => Navigator.of(context).maybePop()),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.screenHorizontal,
                    8,
                    AppSpacing.screenHorizontal,
                    AppSpacing.xl,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: AppSpacing.l,
                    children: <Widget>[
                      _DayCard(record: widget.record),
                      _TypeChips(selected: state.type, onSelect: _viewModel.onTypeChange),
                      AttendanceTextField(
                        label: 'Motivo',
                        value: state.reason,
                        onValueChange: _viewModel.onReasonChange,
                        error: state.reasonError,
                        helperText: 'Cuéntanos qué pasó ese día.',
                        minLines: 4,
                      ),
                      _EvidenceSection(
                        state: state,
                        onPicked: (PickedAttachment file) => _viewModel.onEvidencePicked(
                          uri: file.uri,
                          name: file.name,
                          contentType: file.contentType,
                          sizeInBytes: file.sizeInBytes,
                        ),
                        onRemove: _viewModel.removeEvidence,
                      ),
                      if (errorMessage != null)
                        AttendanceBanner(
                          message: errorMessage,
                          icon: FlowboardIcons.warning,
                          containerColor: AttendanceColors.errorBanner,
                          contentColor: AttendanceColors.onErrorBanner,
                        ),
                      AttendanceBanner(
                        message: 'Tu justificación queda registrada en el día y RR. HH. puede revisarla en '
                            'cualquier momento. Máximo ${JustifyAttendanceUseCase.maxReason} caracteres.',
                        icon: FlowboardIcons.info,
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

/// Card with the day being justified, its punches and its status.
class _DayCard extends StatelessWidget {
  const _DayCard({required this.record});

  final AttendanceRecord record;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return GlassCard(
      padding: const EdgeInsets.all(AppSpacing.l),
      child: Row(
        spacing: AppSpacing.m,
        children: <Widget>[
          const AttendanceIconCircle(icon: FlowboardIcons.calendar),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: <Widget>[
                Text(
                  AttendanceFormatters.longDay(record.workDate),
                  style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w500),
                ),
                Text(
                  AttendanceFormatters.punches(record),
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
          AttendanceStatusChip(status: record.status),
        ],
      ),
    );
  }
}

/// "¿Qué pasó ese día?": the kind of justification as single-choice chips, visible at once instead
/// of hidden in a dropdown.
class _TypeChips extends StatelessWidget {
  const _TypeChips({required this.selected, required this.onSelect});

  final JustificationType selected;
  final ValueChanged<JustificationType> onSelect;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.s,
      children: <Widget>[
        Semantics(
          header: true,
          child: Text('¿Qué pasó ese día?', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
        ),
        Wrap(
          spacing: AppSpacing.s,
          runSpacing: AppSpacing.s,
          children: <Widget>[
            for (final JustificationType type in JustificationType.values)
              ChoiceChip(
                label: Text(type.label),
                selected: type == selected,
                onSelected: (bool _) => onSelect(type),
              ),
          ],
        ),
      ],
    );
  }
}

/// Optional evidence: the picker zone, or the attached file with a button to remove it.
class _EvidenceSection extends StatelessWidget {
  const _EvidenceSection({required this.state, required this.onPicked, required this.onRemove});

  final JustifyAttendanceUiState state;
  final ValueChanged<PickedAttachment> onPicked;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s,
      children: <Widget>[
        Semantics(
          header: true,
          child: Text('Sustento', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
        ),
        if (state.evidenceFile != null)
          AttachmentRow(file: state.evidenceFile!, onRemove: state.isSaving ? null : onRemove)
        else
          AttachmentZone(
            isRequired: false,
            isUploading: state.isUploading,
            onPicked: onPicked,
            error: state.evidenceError,
          ),
      ],
    );
  }
}

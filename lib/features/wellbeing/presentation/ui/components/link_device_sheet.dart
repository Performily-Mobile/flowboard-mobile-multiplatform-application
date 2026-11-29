import 'package:flutter/material.dart';
import 'package:flowboard/core/designsystem/component/flowboard_sheet_header.dart';
import 'package:flowboard/core/designsystem/component/glass_card.dart';
import 'package:flowboard/core/designsystem/theme/app_spacing.dart';
import 'package:flowboard/features/wellbeing/domain/entity/device.dart';
import 'package:flowboard/features/wellbeing/presentation/state/office_detail_ui_state.dart';
import 'package:flowboard/features/wellbeing/presentation/ui/components/device_row.dart';
import 'package:flowboard/features/wellbeing/presentation/ui/components/wellbeing_fields.dart';

/// Content of the "Vincular dispositivo" sheet.
///
/// The user types the code or taps a device of the inventory to fill it in. The backend error
/// (unknown code or already linked) is shown below the field.
class LinkDeviceSheet extends StatelessWidget {
  /// Creates the content.
  const LinkDeviceSheet({
    super.key,
    required this.officeName,
    required this.form,
    required this.onCodeChange,
    required this.onLink,
    required this.onDismiss,
  });

  final String officeName;
  final LinkDeviceForm form;
  final ValueChanged<String> onCodeChange;
  final VoidCallback onLink;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Color muted = theme.colorScheme.onSurfaceVariant;
    final String? inventoryError = form.inventoryError;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.screenHorizontal, 0, AppSpacing.screenHorizontal, AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.m,
        children: <Widget>[
          FlowboardSheetHeader(
            title: 'Vincular dispositivo',
            subtitle: 'Se asignará a $officeName. Solo puedes vincular dispositivos que estén en el inventario.',
          ),
          WellbeingTextField(
            label: 'Código del dispositivo',
            hint: 'Ej. SNS-0042',
            value: form.code,
            onValueChange: onCodeChange,
            error: form.codeError,
            textCapitalization: TextCapitalization.characters,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) {
              if (!form.isLinking && form.code.trim().isNotEmpty) onLink();
            },
          ),
          Text('Disponibles en inventario', style: theme.textTheme.titleSmall?.copyWith(color: muted)),
          if (form.isLoadingInventory)
            const Center(
              child: SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2)),
            )
          else if (inventoryError != null)
            Text(inventoryError, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.error))
          else if (form.inventory.isEmpty)
            Text('No hay dispositivos disponibles en el inventario.',
                style: theme.textTheme.bodyMedium?.copyWith(color: muted))
          else
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 240),
              child: GlassCard(
                child: ListView(
                  shrinkWrap: true,
                  padding: EdgeInsets.zero,
                  children: <Widget>[
                    for (final Device device in form.inventory)
                      DeviceRow(device: device, showLastReading: false, onTap: () => onCodeChange(device.code)),
                  ],
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.s),
            child: Row(
              spacing: AppSpacing.m,
              children: <Widget>[
                Expanded(
                  child: OutlinedButton(
                    onPressed: onDismiss,
                    style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                    child: const Text('Cancelar'),
                  ),
                ),
                Expanded(
                  child: FilledButton(
                    onPressed: !form.isLinking && form.code.trim().isNotEmpty ? onLink : null,
                    child: form.isLinking
                        ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                        : const Text('Vincular'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

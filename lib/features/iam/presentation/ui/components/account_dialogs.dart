import 'package:flutter/material.dart';
import 'package:flowboard/core/designsystem/component/glass_dialog.dart';
import 'package:flowboard/core/designsystem/icon/flowboard_icons.dart';
import 'package:flowboard/core/designsystem/theme/app_spacing.dart';
import 'package:flowboard/features/iam/presentation/ui/components/iam_common.dart';
import 'package:flowboard/features/iam/presentation/ui/components/iam_fields.dart';

// Dialogs of the account shared by "Cuenta y seguridad" and the "Mi cuenta" section of the profile.

/// Confirmation shown before signing out.
class SignOutDialog extends StatelessWidget {
  const SignOutDialog({super.key, required this.onConfirm, required this.onDismiss});

  final VoidCallback onConfirm;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return GlassDialog(
      icon: Icon(Icons.logout, color: scheme.error),
      title: '¿Cerrar sesión?',
      content: Text(
        'Tu sesión terminará en este dispositivo y se borrarán los datos de acceso guardados. Necesitarás tu '
        'contraseña para volver a ingresar.',
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
      ),
      actions: <Widget>[
        TextButton(onPressed: onDismiss, child: const Text('Cancelar')),
        FilledButton(
          onPressed: onConfirm,
          style: FilledButton.styleFrom(backgroundColor: scheme.error, foregroundColor: scheme.onError),
          child: const Text('Cerrar sesión'),
        ),
      ],
    );
  }
}

/// Dialog that asks the Flowboard password before turning off the protection of the payslips.
class DisablePayslipLockDialog extends StatelessWidget {
  const DisablePayslipLockDialog({
    super.key,
    required this.email,
    required this.password,
    required this.isPasswordVisible,
    required this.error,
    required this.isSaving,
    required this.onPasswordChange,
    required this.onToggleVisibility,
    required this.onConfirm,
    required this.onDismiss,
  });

  final String email;
  final String password;
  final bool isPasswordVisible;
  final String? error;
  final bool isSaving;
  final ValueChanged<String> onPasswordChange;
  final VoidCallback onToggleVisibility;
  final VoidCallback onConfirm;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return GlassDialog(
      icon: const Icon(FlowboardIcons.lock),
      title: '¿Dejar de proteger tus boletas?',
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.l,
        children: <Widget>[
          Text(
            'Cualquier persona con tu teléfono desbloqueado podrá ver tu remuneración. Para confirmar, '
            'ingresa la contraseña de Flowboard de $email.',
            style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          IamPasswordField(
            label: 'Contraseña de Flowboard',
            value: password,
            onValueChange: onPasswordChange,
            isVisible: isPasswordVisible,
            onToggleVisibility: onToggleVisibility,
            errorText: error,
            enabled: !isSaving,
            autofillHints: const <String>[AutofillHints.password],
            textInputAction: TextInputAction.done,
            onSubmitted: (String _) => onConfirm(),
          ),
        ],
      ),
      actions: <Widget>[
        TextButton(onPressed: isSaving ? null : onDismiss, child: const Text('Cancelar')),
        FilledButton(
          onPressed: isSaving || password.isEmpty ? null : onConfirm,
          child: isSaving ? const IamButtonProgress() : const Text('Desactivar'),
        ),
      ],
    );
  }
}

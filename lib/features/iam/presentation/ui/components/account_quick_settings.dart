import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flowboard/core/designsystem/component/glass_card.dart';
import 'package:flowboard/core/designsystem/component/glass_dialog.dart';
import 'package:flowboard/core/designsystem/icon/flowboard_icons.dart';
import 'package:flowboard/core/designsystem/theme/app_spacing.dart';
import 'package:flowboard/core/di/injection.dart';
import 'package:flowboard/core/navigation/app_routes.dart';
import 'package:flowboard/core/navigation/modal_sync.dart';
import 'package:flowboard/features/iam/presentation/state/account_security_ui_state.dart';
import 'package:flowboard/features/iam/presentation/ui/components/account_dialogs.dart';
import 'package:flowboard/features/iam/presentation/ui/components/iam_common.dart';
import 'package:flowboard/features/iam/presentation/viewmodel/account_security_view_model.dart';

/// "Mi cuenta" section placed at the end of the profile of the employee, who has no "Más" tab.
///
/// It has the switch that protects the payslips, the entry to "Cuenta y seguridad" and the
/// "Cerrar sesión" button, with the same look as the options of "Más" of HR.
class AccountQuickSettings extends StatefulWidget {
  /// Creates the section.
  const AccountQuickSettings({super.key});

  @override
  State<AccountQuickSettings> createState() => _AccountQuickSettingsState();
}

class _AccountQuickSettingsState extends State<AccountQuickSettings> {
  late final AccountSecurityViewModel _viewModel = getIt<AccountSecurityViewModel>();
  late final ModalSync<AccountDialog> _dialog =
      ModalSync<AccountDialog>(open: _openDialog, onDismissed: _viewModel.closeDialog);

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
    if (!mounted) return;
    final AccountSecurityUiState state = _viewModel.state;
    final AccountDialog dialog = state.activeDialog;
    _dialog.sync(context, dialog == AccountDialog.none ? null : dialog);
    final String? message = state.snackbarMessage;
    if (message != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
      scheduleMicrotask(_viewModel.consumeMessage);
    }
  }

  Future<void> _openDialog(BuildContext context, AccountDialog dialog) {
    return showGlassDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) => ListenableBuilder(
        listenable: _viewModel,
        builder: (BuildContext context, Widget? child) {
          final AccountSecurityUiState state = _viewModel.state;
          if (dialog == AccountDialog.disablePayslipLock) {
            return DisablePayslipLockDialog(
              email: state.username,
              password: state.password,
              isPasswordVisible: state.isPasswordVisible,
              error: state.passwordError,
              isSaving: state.isSavingPayslipLock,
              onPasswordChange: _viewModel.onPasswordChange,
              onToggleVisibility: _viewModel.togglePasswordVisibility,
              onConfirm: _viewModel.confirmDisablePayslipLock,
              onDismiss: _viewModel.closeDialog,
            );
          }
          return SignOutDialog(onConfirm: _viewModel.confirmSignOut, onDismiss: _viewModel.closeDialog);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _viewModel,
      builder: (BuildContext context, Widget? child) {
        final AccountSecurityUiState state = _viewModel.state;
        final ThemeData theme = Theme.of(context);
        final ColorScheme scheme = theme.colorScheme;
        final bool lockBusy = state.isLoadingPayslipLock || state.isSavingPayslipLock;
        final String? errorMessage = state.errorMessage;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.s,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.only(left: AppSpacing.xs),
              child: Semantics(
                header: true,
                child: Text(
                  'Mi cuenta',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
            GlassCard(
              child: Column(
                children: <Widget>[
                  _AccountRow(
                    icon: Icons.fingerprint,
                    title: 'Proteger mis boletas',
                    subtitle: state.payslipLockEnabled ? 'Pide huella o PIN para verlas' : 'Se muestran sin verificación',
                    onTap: lockBusy ? null : () => _viewModel.onPayslipLockChanged(!state.payslipLockEnabled),
                    trailing: Switch(
                      value: state.payslipLockEnabled,
                      onChanged: lockBusy ? null : _viewModel.onPayslipLockChanged,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(left: 72, right: AppSpacing.l),
                    child: Divider(height: 1, color: scheme.outlineVariant.withValues(alpha: 0.5)),
                  ),
                  _AccountRow(
                    icon: FlowboardIcons.lock,
                    title: 'Cuenta y seguridad',
                    subtitle: 'Contraseña, idioma y términos',
                    onTap: () => Navigator.of(context).pushNamed(AppRoutes.account),
                    trailing: Icon(FlowboardIcons.chevronRight, color: scheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            if (errorMessage != null) IamBanner(text: errorMessage),
            const SizedBox(height: AppSpacing.s),
            // Same look as the "Cancelar" buttons (edge and fill of the cards); only the text and
            // icon keep the error color, to mark that it ends the session.
            OutlinedButton.icon(
              onPressed: state.isSigningOut ? null : () => _viewModel.openDialog(AccountDialog.signOut),
              style: OutlinedButton.styleFrom(
                foregroundColor: scheme.error,
                minimumSize: const Size.fromHeight(52),
              ),
              icon: state.isSigningOut ? const IamButtonProgress() : const Icon(Icons.logout),
              label: const Text('Cerrar sesión'),
            ),
          ],
        );
      },
    );
  }
}

/// Row of the section: round icon, title, short description and a trailing switch or chevron.
class _AccountRow extends StatelessWidget {
  const _AccountRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.trailing,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Widget trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.l, AppSpacing.m, AppSpacing.m, AppSpacing.m),
        child: Row(
          spacing: AppSpacing.l,
          children: <Widget>[
            GlassIconBadge(icon: icon),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: <Widget>[
                  Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: theme.textTheme.bodyLarge),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            trailing,
          ],
        ),
      ),
    );
  }
}

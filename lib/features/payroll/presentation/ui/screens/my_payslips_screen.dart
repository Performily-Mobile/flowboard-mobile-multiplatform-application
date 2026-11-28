import 'package:flutter/material.dart';
import 'package:flowboard/core/designsystem/component/collapsing_header_layout.dart';
import 'package:flowboard/core/designsystem/component/flowboard_search_field.dart';
import 'package:flowboard/core/designsystem/component/flowboard_top_bar.dart';
import 'package:flowboard/core/designsystem/component/glass_card.dart';
import 'package:flowboard/core/designsystem/component/skeleton.dart';
import 'package:flowboard/core/designsystem/icon/flowboard_icons.dart';
import 'package:flowboard/core/designsystem/theme/app_spacing.dart';
import 'package:flowboard/core/di/injection.dart';
import 'package:flowboard/features/payroll/domain/entity/payslip.dart';
import 'package:flowboard/features/payroll/presentation/state/my_payslips_ui_state.dart';
import 'package:flowboard/features/payroll/presentation/ui/components/payroll_colors.dart';
import 'package:flowboard/features/payroll/presentation/ui/components/payroll_common.dart';
import 'package:flowboard/features/payroll/presentation/ui/components/payroll_formatters.dart';
import 'package:flowboard/features/payroll/presentation/ui/components/payroll_link_opener.dart';
import 'package:flowboard/features/payroll/presentation/ui/navigation/payroll_routes.dart';
import 'package:flowboard/features/payroll/presentation/viewmodel/my_payslips_view_model.dart';

/// "Mis boletas" of the employee: tab "Boletas" (MA-64, MA-65, user flow UF-03).
///
/// The payslips are hidden behind a verification card until the employee unlocks them with the
/// fingerprint or the password; then the published payslips of the year are listed.
class MyPayslipsScreen extends StatefulWidget {
  /// Creates the screen.
  const MyPayslipsScreen({super.key});

  @override
  State<MyPayslipsScreen> createState() => _MyPayslipsScreenState();
}

class _MyPayslipsScreenState extends State<MyPayslipsScreen> {
  late final MyPayslipsViewModel _viewModel = getIt<MyPayslipsViewModel>();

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
    final PayslipsSnackbar? snackbar = _viewModel.state.snackbar;
    if (snackbar == null) return;
    final String? url = snackbar.openUrl;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(snackbar.message),
        action: url == null ? null : SnackBarAction(label: 'Abrir', onPressed: () => openPayslipLink(url)),
      ),
    );
    _viewModel.onSnackbarShown();
  }

  void _openViewer(Payslip payslip) {
    Navigator.of(context).pushNamed(
      PayrollRoutes.payslipViewer,
      arguments: PayslipViewerArgs(payslipId: payslip.id, title: 'Boleta ${payslip.period.inlineLabel}'),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _viewModel,
      builder: (BuildContext context, Widget? child) {
        final MyPayslipsUiState state = _viewModel.state;
        return Scaffold(
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const FlowboardTopBar(title: 'Mis boletas'),
              Expanded(
                child: state.isCheckingLock
                    ? const IgnorePointer(child: SkeletonList(itemCount: 4, showAvatar: false))
                    : state.isLocked
                    ? _LockedPayslips(
                        isVerifying: state.isVerifying,
                        message: state.lockMessage,
                        messageIsError: state.lockMessageIsError,
                        preferPassword: state.preferPassword,
                        onUnlockWithFingerprint: () => _viewModel.unlock(withPassword: false),
                        onUsePassword: () => _viewModel.unlock(withPassword: true),
                      )
                    : _PayslipsList(
                        state: state,
                        onYearSelected: _viewModel.onYearSelected,
                        onQueryChange: _viewModel.onQueryChange,
                        onRetry: _viewModel.load,
                        onOpen: _openViewer,
                        onDownload: _viewModel.download,
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// MA-64: the list placeholder behind the "Tus boletas están protegidas" card.
class _LockedPayslips extends StatelessWidget {
  const _LockedPayslips({
    required this.isVerifying,
    required this.message,
    required this.messageIsError,
    required this.preferPassword,
    required this.onUnlockWithFingerprint,
    required this.onUsePassword,
  });

  final bool isVerifying;
  final String? message;
  final bool messageIsError;

  /// True when the fingerprint cannot be used: the PIN or password becomes the main button.
  final bool preferPassword;
  final VoidCallback onUnlockWithFingerprint;
  final VoidCallback onUsePassword;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final String? error = message;
    return Stack(
      children: <Widget>[
        const IgnorePointer(child: ExcludeSemantics(child: SkeletonList(itemCount: 4, showAvatar: false))),
        Align(
          alignment: const Alignment(0, -0.25),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
            child: GlassCard(
              blur: true,
              radius: 28,
              padding: const EdgeInsets.fromLTRB(AppSpacing.xl, 28, AppSpacing.xl, AppSpacing.l),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Center(
                    child: Container(
                      width: 64,
                      height: 64,
                      decoration: const BoxDecoration(shape: BoxShape.circle, color: PayrollColors.lockContainer),
                      child: Icon(FlowboardIcons.lock, size: 28, color: scheme.primary),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.l),
                  Text(
                    'Tus boletas están protegidas',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w400, color: scheme.onSurface),
                  ),
                  const SizedBox(height: AppSpacing.m),
                  Text(
                    'Verifica tu identidad para ver tu remuneración y descargar tus boletas.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                  const SizedBox(height: AppSpacing.l),
                  if (error != null) ...<Widget>[
                    _LockMessage(text: error, isError: messageIsError),
                    const SizedBox(height: AppSpacing.l),
                  ],
                  FilledButton.icon(
                    onPressed: isVerifying ? null : (preferPassword ? onUsePassword : onUnlockWithFingerprint),
                    icon: isVerifying
                        ? const PayrollButtonProgress()
                        : Icon(preferPassword ? Icons.pin_outlined : Icons.fingerprint, size: 20),
                    label: Text(preferPassword ? 'Usar PIN o contraseña' : 'Desbloquear con huella'),
                  ),
                  const SizedBox(height: AppSpacing.s),
                  TextButton(
                    onPressed: isVerifying ? null : (preferPassword ? onUnlockWithFingerprint : onUsePassword),
                    child: Text(preferPassword ? 'Intentar con huella' : 'Usar PIN o contraseña'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Message under the lock card: red with an error icon when the check failed, or a quiet info note
/// when it only explains what the employee has to do.
class _LockMessage extends StatelessWidget {
  const _LockMessage({required this.text, required this.isError});

  final String text;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final Color color = isError ? scheme.onErrorContainer : scheme.onSecondaryContainer;
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.m),
        decoration: BoxDecoration(
          color: isError ? scheme.errorContainer : scheme.secondaryContainer,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.s,
          children: <Widget>[
            Icon(isError ? FlowboardIcons.warning : FlowboardIcons.info, size: 18, color: color),
            Expanded(child: Text(text, style: theme.textTheme.bodySmall?.copyWith(color: color))),
          ],
        ),
      ),
    );
  }
}

/// MA-65: search box and year chips that slide away while scrolling, the payslips of the year and
/// the note about pending deposits.
class _PayslipsList extends StatelessWidget {
  const _PayslipsList({
    required this.state,
    required this.onYearSelected,
    required this.onQueryChange,
    required this.onRetry,
    required this.onOpen,
    required this.onDownload,
  });

  final MyPayslipsUiState state;
  final ValueChanged<int> onYearSelected;
  final ValueChanged<String> onQueryChange;
  final VoidCallback onRetry;
  final ValueChanged<Payslip> onOpen;
  final ValueChanged<Payslip> onDownload;

  @override
  Widget build(BuildContext context) {
    return CollapsingHeaderLayout(
      showHeaderKey: Object.hash(state.selectedYear, state.payslips.length, state.errorMessage != null),
      header: Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.screenHorizontal, 4, AppSpacing.screenHorizontal, 12),
        child: Column(
          spacing: AppSpacing.m,
          children: <Widget>[
            FlowboardSearchField(
              query: state.query,
              onQueryChange: onQueryChange,
              placeholder: 'Buscar por mes, monto o estado',
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                spacing: AppSpacing.s,
                children: <Widget>[
                  for (final int year in state.years)
                    FilterChip(
                      label: Text('$year'),
                      selected: year == state.selectedYear,
                      showCheckmark: true,
                      onSelected: (_) => onYearSelected(year),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
      contentBuilder: (BuildContext context, EdgeInsets contentPadding) => _content(context, contentPadding.top),
    );
  }

  Widget _content(BuildContext context, double headerHeight) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final String? error = state.errorMessage;
    if (state.isLoading && state.payslips.isEmpty) {
      return SkeletonList(
        itemCount: 5,
        padding: EdgeInsets.fromLTRB(AppSpacing.screenHorizontal, headerHeight + 4, AppSpacing.screenHorizontal, 0),
      );
    }
    if (error != null && state.payslips.isEmpty) {
      return PayrollMessageState(
        title: 'No se pudieron cargar tus boletas',
        message: error,
        actionLabel: 'Reintentar',
        onAction: onRetry,
        topPadding: headerHeight + 48,
      );
    }
    if (state.payslips.isEmpty) {
      return PayrollMessageState(
        title: 'No tienes boletas en ${state.selectedYear}',
        message: 'Cuando Recursos Humanos publique tus boletas de pago aparecerán aquí.',
        topPadding: headerHeight + 48,
      );
    }
    final List<Payslip> visible = state.visiblePayslips;
    if (visible.isEmpty) {
      return PayrollMessageState(
        title: 'No encontramos boletas',
        message: 'Ninguna boleta de ${state.selectedYear} coincide con "${state.query.trim()}".',
        actionLabel: 'Limpiar búsqueda',
        onAction: () => onQueryChange(''),
        topPadding: headerHeight + 48,
      );
    }
    return ListView.builder(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.screenHorizontal,
        headerHeight + 4,
        AppSpacing.screenHorizontal,
        AppSpacing.xl + MediaQuery.paddingOf(context).bottom,
      ),
      itemCount: visible.length + 2,
      itemBuilder: (BuildContext context, int index) {
        if (index == 0) {
          return Text(
            visible.length == 1 ? '1 boleta' : '${visible.length} boletas',
            style: theme.textTheme.labelMedium?.copyWith(color: scheme.onSurfaceVariant),
          );
        }
        if (index == visible.length + 1) {
          return state.hasPending
              ? Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.m),
                  child: Text(
                    'Pendiente: el depósito aún no ha sido registrado por Recursos Humanos.',
                    style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                )
              : const SizedBox.shrink();
        }
        final Payslip payslip = visible[index - 1];
        return Padding(
          key: ValueKey<int>(payslip.id),
          padding: const EdgeInsets.only(top: AppSpacing.m),
          child: _PayslipCard(
            payslip: payslip,
            isDownloading: state.downloadingId == payslip.id,
            onTap: () => onOpen(payslip),
            onDownload: () => onDownload(payslip),
          ),
        );
      },
    );
  }
}

/// White card of one payslip, like the cards of Solicitudes: month and issue date with the payment
/// status on top, and the net amount with the download button below.
class _PayslipCard extends StatelessWidget {
  const _PayslipCard({
    required this.payslip,
    required this.isDownloading,
    required this.onTap,
    required this.onDownload,
  });

  final Payslip payslip;
  final bool isDownloading;
  final VoidCallback onTap;
  final VoidCallback onDownload;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Color muted = theme.colorScheme.onSurfaceVariant;
    final String amount = PayrollFormatters.money(payslip.netAmount);
    return GlassCard(
      onTap: onTap,
      padding: const EdgeInsets.fromLTRB(AppSpacing.l, AppSpacing.l, AppSpacing.m, AppSpacing.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.m,
        children: <Widget>[
          Row(
            spacing: AppSpacing.m,
            children: <Widget>[
              const PayrollIconAvatar(),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: <Widget>[
                    Text(
                      payslip.period.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    Text(
                      'Emitida el ${PayrollFormatters.shortDate(payslip.issueDate)}',
                      style: theme.textTheme.bodyMedium?.copyWith(color: muted),
                    ),
                  ],
                ),
              ),
              PayrollChip.payment(payslip.payment.status),
            ],
          ),
          Row(
            children: <Widget>[
              const SizedBox(width: 40 + AppSpacing.m),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text('Pago total', style: theme.textTheme.labelMedium?.copyWith(color: muted)),
                    Text(
                      amount,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
              if (isDownloading)
                const SizedBox(width: 48, height: 48, child: Center(child: PayrollButtonProgress()))
              else
                TextButton.icon(
                  onPressed: onDownload,
                  icon: const Icon(FlowboardIcons.download, size: 18),
                  label: const Text('Descargar'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

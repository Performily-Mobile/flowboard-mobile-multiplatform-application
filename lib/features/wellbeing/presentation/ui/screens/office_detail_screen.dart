import 'package:flutter/material.dart';
import 'package:flowboard/core/designsystem/component/flowboard_top_bar.dart';
import 'package:flowboard/core/designsystem/component/glass_card.dart';
import 'package:flowboard/core/designsystem/component/glass_dialog.dart';
import 'package:flowboard/core/designsystem/component/glass_sheet.dart';
import 'package:flowboard/core/designsystem/component/skeleton.dart';
import 'package:flowboard/core/designsystem/icon/flowboard_icons.dart';
import 'package:flowboard/core/designsystem/theme/app_spacing.dart';
import 'package:flowboard/core/di/injection.dart';
import 'package:flowboard/core/navigation/modal_sync.dart';
import 'package:flowboard/features/wellbeing/domain/entity/device.dart';
import 'package:flowboard/features/wellbeing/domain/entity/metric_status.dart';
import 'package:flowboard/features/wellbeing/domain/entity/office_status.dart';
import 'package:flowboard/features/wellbeing/domain/valueobject/health_indicator.dart';
import 'package:flowboard/features/wellbeing/presentation/state/office_detail_ui_state.dart';
import 'package:flowboard/features/wellbeing/presentation/ui/components/device_row.dart';
import 'package:flowboard/features/wellbeing/presentation/ui/components/link_device_sheet.dart';
import 'package:flowboard/features/wellbeing/presentation/ui/components/metric_status_card.dart';
import 'package:flowboard/features/wellbeing/presentation/ui/components/status_banner.dart';
import 'package:flowboard/features/wellbeing/presentation/ui/components/wellbeing_auto_refresh.dart';
import 'package:flowboard/features/wellbeing/presentation/ui/components/wellbeing_formatters.dart';
import 'package:flowboard/features/wellbeing/presentation/ui/components/wellbeing_message_state.dart';
import 'package:flowboard/features/wellbeing/presentation/ui/navigation/wellbeing_navigation.dart';
import 'package:flowboard/features/wellbeing/presentation/viewmodel/office_detail_view_model.dart';

/// Sheet open on the detail of a space.
enum _DetailSheet { link }

/// Indicators of a space and its devices.
///
/// It shows the notice that applies, one card per metric and the linked devices. The actions
/// "Configurar umbrales" and "Ver histórico" sit right below the address, where they are seen
/// without scrolling. The status reloads every 30 seconds and when coming back from thresholds.
class OfficeDetailScreen extends StatefulWidget {
  /// Creates the screen for [officeId].
  const OfficeDetailScreen({super.key, required this.officeId});

  final int officeId;

  @override
  State<OfficeDetailScreen> createState() => _OfficeDetailScreenState();
}

class _OfficeDetailScreenState extends State<OfficeDetailScreen> with WellbeingAutoRefresh<OfficeDetailScreen> {
  late final OfficeDetailViewModel _viewModel = getIt<OfficeDetailViewModel>();
  late final ModalSync<_DetailSheet> _linkSheet =
      ModalSync<_DetailSheet>(open: _openLinkSheet, onDismissed: _viewModel.dismissLinkSheet);
  late final ModalSync<Device> _unlinkDialog =
      ModalSync<Device>(open: _openUnlinkDialog, onDismissed: _viewModel.dismissUnlink);

  @override
  void initState() {
    super.initState();
    _viewModel.addListener(_onStateChanged);
    _viewModel.load(widget.officeId);
    startAutoRefresh();
  }

  @override
  void dispose() {
    stopAutoRefresh();
    _viewModel.removeListener(_onStateChanged);
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Future<void> onRefresh() => _viewModel.load(widget.officeId);

  void _onStateChanged() {
    if (!mounted) return;
    final OfficeDetailUiState state = _viewModel.state;
    _linkSheet.sync(context, state.isLinkSheetVisible ? _DetailSheet.link : null);
    _unlinkDialog.sync(context, state.deviceToUnlink);
    final String? message = state.snackbarMessage;
    if (message != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
      _viewModel.onSnackbarShown();
    }
  }

  Future<void> _openLinkSheet(BuildContext context, _DetailSheet sheet) async {
    await showGlassBottomSheet<void>(
      context: context,
      builder: (BuildContext sheetContext) => ListenableBuilder(
        listenable: _viewModel,
        builder: (BuildContext context, Widget? child) => LinkDeviceSheet(
          officeName: _viewModel.state.status?.office.name ?? 'este espacio',
          form: _viewModel.state.linkForm,
          onCodeChange: _viewModel.onLinkCodeChange,
          onLink: _viewModel.link,
          onDismiss: _viewModel.dismissLinkSheet,
        ),
      ),
    );
  }

  Future<void> _openUnlinkDialog(BuildContext context, Device device) async {
    await showGlassDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) => ListenableBuilder(
        listenable: _viewModel,
        builder: (BuildContext context, Widget? child) {
          final OfficeDetailUiState state = _viewModel.state;
          return GlassDialog(
            title: '¿Desvincular ${device.code}?',
            content: Text(
              'El dispositivo dejará de enviar lecturas a ${state.status?.office.name ?? 'este espacio'} '
              'y volverá al inventario. Las lecturas ya registradas se conservan.',
            ),
            actions: <Widget>[
              TextButton(onPressed: state.isUnlinking ? null : _viewModel.dismissUnlink, child: const Text('Cancelar')),
              FilledButton(
                onPressed: state.isUnlinking ? null : _viewModel.confirmUnlink,
                child: state.isUnlinking
                    ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Text('Desvincular'),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _openThresholds(OfficeStatus status) async {
    await Navigator.of(context, rootNavigator: true).pushNamed(
      WellbeingRoutes.thresholds,
      arguments: OfficeArgs(officeId: status.office.id, officeName: status.office.name),
    );
    if (mounted) _viewModel.load(widget.officeId);
  }

  void _openHistory(OfficeStatus status) {
    Navigator.of(context).pushNamed(
      WellbeingRoutes.readingHistory,
      arguments: OfficeArgs(officeId: status.office.id, officeName: status.office.name),
    );
  }

  @override
  Widget build(BuildContext context) {
    final NavigatorState navigator = Navigator.of(context);
    return ListenableBuilder(
      listenable: _viewModel,
      builder: (BuildContext context, Widget? child) {
        final OfficeDetailUiState state = _viewModel.state;
        final OfficeStatus? status = state.status;
        return Scaffold(
          body: Column(
            children: <Widget>[
              FlowboardTopBar(
                title: status?.office.name ?? 'Indicadores',
                onBack: navigator.canPop() ? () => navigator.maybePop() : null,
              ),
              Expanded(child: _body(context, state, status)),
            ],
          ),
        );
      },
    );
  }

  Widget _body(BuildContext context, OfficeDetailUiState state, OfficeStatus? status) {
    if (state.isLoading) return const SkeletonDetail(showTabs: false);
    if (status == null) {
      return ListView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.screenHorizontal, AppSpacing.xl, AppSpacing.screenHorizontal, 0),
        children: <Widget>[
          WellbeingMessageState(
            title: 'No se pudo cargar el espacio',
            message: state.errorMessage ?? 'Inténtalo nuevamente.',
            actionLabel: 'Reintentar',
            onAction: _viewModel.retry,
          ),
        ],
      );
    }
    final ThemeData theme = Theme.of(context);
    final Color muted = theme.colorScheme.onSurfaceVariant;
    final (String, BannerTone)? banner = _bannerFor(status);
    final String place = <String?>[status.office.area, status.office.location.summary]
        .whereType<String>()
        .join(' · ');
    return RefreshIndicator(
      onRefresh: _viewModel.retry,
      child: ListView(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.screenHorizontal,
          AppSpacing.xs,
          AppSpacing.screenHorizontal,
          AppSpacing.xl + MediaQuery.paddingOf(context).bottom,
        ),
        children: <Widget>[
          Text(place, style: theme.textTheme.bodyMedium?.copyWith(color: muted)),
          const SizedBox(height: AppSpacing.m),
          Row(
            spacing: AppSpacing.m,
            children: <Widget>[
              Expanded(
                child: FilledButton.tonalIcon(
                  onPressed: () => _openThresholds(status),
                  style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                  icon: const Icon(Icons.tune, size: 18),
                  label: const Text('Umbrales', maxLines: 1, overflow: TextOverflow.ellipsis),
                ),
              ),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _openHistory(status),
                  style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                  icon: const Icon(Icons.show_chart, size: 18),
                  label: const Text('Histórico', maxLines: 1, overflow: TextOverflow.ellipsis),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.l),
          if (state.errorMessage != null) ...<Widget>[
            const StatusBanner(
              message: 'No se pudo actualizar. Mostrando el último dato disponible.',
              tone: BannerTone.warning,
            ),
            const SizedBox(height: AppSpacing.itemGap),
          ],
          if (banner != null) ...<Widget>[
            StatusBanner(message: banner.$1, tone: banner.$2),
            const SizedBox(height: AppSpacing.itemGap),
          ],
          for (final MetricStatus metric in status.metrics) ...<Widget>[
            MetricStatusCard(metric: metric),
            const SizedBox(height: AppSpacing.itemGap),
          ],
          const SizedBox(height: AppSpacing.m),
          Row(
            children: <Widget>[
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text('Dispositivos', style: theme.textTheme.titleMedium),
                ),
              ),
              TextButton.icon(
                onPressed: _viewModel.showLinkSheet,
                icon: const Icon(FlowboardIcons.add, size: 18),
                label: const Text('Vincular'),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s),
          if (status.devices.isEmpty)
            Text(
              'No hay dispositivos vinculados. Vincula uno para empezar a recibir lecturas.',
              style: theme.textTheme.bodyMedium?.copyWith(color: muted),
            )
          else ...<Widget>[
            GlassCard(
              child: Column(
                children: <Widget>[
                  for (int i = 0; i < status.devices.length; i++) ...<Widget>[
                    if (i > 0)
                      Divider(height: 1, indent: 72, color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5)),
                    DeviceRow(device: status.devices[i], onTap: () => _viewModel.requestUnlink(status.devices[i])),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.s),
            Text('Toca un dispositivo para desvincularlo.', style: theme.textTheme.bodySmall?.copyWith(color: muted)),
          ],
        ],
      ),
    );
  }

  /// Notice at the top, in this order of priority: no reading at all, the space stopped
  /// reporting, one metric stopped reporting, or an up-to-date metric in a poor or hazardous level.
  static (String, BannerTone)? _bannerFor(OfficeStatus status) {
    final DateTime? lastReading = status.lastReadingAt;
    if (lastReading == null) {
      return (
        status.devices.isEmpty
            ? 'Este espacio todavía no tiene lecturas. Vincula un dispositivo de medición para empezar a monitorearlo.'
            : 'Este espacio todavía no tiene lecturas. Los dispositivos vinculados aún no han enviado datos.',
        BannerTone.warning,
      );
    }
    if (!status.upToDate) {
      return (
        'No reporta lecturas desde hace ${WellbeingFormatters.elapsed(lastReading)}. '
            'Mientras no haya datos recientes no se calcula su indicador.',
        BannerTone.warning,
      );
    }
    for (final MetricStatus metric in status.metrics) {
      final DateTime? recorded = metric.lastRecordedAt;
      if (!metric.upToDate && recorded != null) {
        return (
          '${WellbeingFormatters.alertName(metric.metricType)} no reporta lecturas desde hace '
              '${WellbeingFormatters.elapsed(recorded)}. No se calcula su indicador.',
          BannerTone.warning,
        );
      }
    }
    final MetricStatus? worst = status.worstMetric;
    final HealthIndicator? indicator = worst?.indicator;
    if (worst == null || indicator == null || !indicator.isWorseThan(HealthIndicator.acceptable)) return null;
    final DateTime? recorded = worst.lastRecordedAt;
    final String time = recorded == null ? '' : ' (última lectura ${WellbeingFormatters.time(recorded)})';
    return (
      '${WellbeingFormatters.alertName(worst.metricType)} en nivel ${WellbeingFormatters.levelName(indicator)}$time.',
      BannerTone.danger,
    );
  }
}

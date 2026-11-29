import 'package:flutter/material.dart';
import 'package:flowboard/core/designsystem/component/flowboard_top_bar.dart';
import 'package:flowboard/core/designsystem/component/skeleton.dart';
import 'package:flowboard/core/designsystem/icon/flowboard_icons.dart';
import 'package:flowboard/core/designsystem/theme/app_spacing.dart';
import 'package:flowboard/core/di/injection.dart';
import 'package:flowboard/features/wellbeing/domain/entity/office_status.dart';
import 'package:flowboard/features/wellbeing/presentation/state/offices_ui_state.dart';
import 'package:flowboard/features/wellbeing/presentation/ui/components/device_row.dart';
import 'package:flowboard/features/wellbeing/presentation/ui/components/office_card.dart';
import 'package:flowboard/features/wellbeing/presentation/ui/components/status_banner.dart';
import 'package:flowboard/features/wellbeing/presentation/ui/components/wellbeing_auto_refresh.dart';
import 'package:flowboard/features/wellbeing/presentation/ui/components/wellbeing_message_state.dart';
import 'package:flowboard/features/wellbeing/presentation/ui/navigation/wellbeing_navigation.dart';
import 'package:flowboard/features/wellbeing/presentation/viewmodel/offices_view_model.dart';

/// "Espacios": overall environmental state of each workspace.
///
/// It reloads every 30 seconds while it is visible and when the user comes back from another
/// screen of the space.
class OfficesScreen extends StatefulWidget {
  /// Creates the screen.
  const OfficesScreen({super.key});

  @override
  State<OfficesScreen> createState() => _OfficesScreenState();
}

class _OfficesScreenState extends State<OfficesScreen> with WellbeingAutoRefresh<OfficesScreen> {
  late final OfficesViewModel _viewModel = getIt<OfficesViewModel>();

  @override
  void initState() {
    super.initState();
    _viewModel.load();
    startAutoRefresh();
  }

  @override
  void dispose() {
    stopAutoRefresh();
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Future<void> onRefresh() => _viewModel.load();

  Future<void> _openOffice(int officeId) async {
    await Navigator.of(context).pushNamed(WellbeingRoutes.officeDetail, arguments: OfficeArgs(officeId: officeId));
    if (mounted) _viewModel.load();
  }

  Future<void> _newOffice() async {
    final Object? result = await Navigator.of(context, rootNavigator: true).pushNamed(WellbeingRoutes.newOffice);
    if (!mounted) return;
    _viewModel.load();
    if (result is int) await _openOffice(result);
  }

  @override
  Widget build(BuildContext context) {
    final NavigatorState navigator = Navigator.of(context);
    return ListenableBuilder(
      listenable: _viewModel,
      builder: (BuildContext context, Widget? child) {
        final OfficesUiState state = _viewModel.state;
        return Scaffold(
          floatingActionButton: FloatingActionButton.extended(
            onPressed: _newOffice,
            icon: const Icon(FlowboardIcons.add),
            label: const Text('Nuevo espacio'),
          ),
          body: Column(
            children: <Widget>[
              FlowboardTopBar(
                title: 'Espacios',
                subtitle: 'Temperatura, iluminación y calidad del aire',
                onBack: navigator.canPop() ? () => navigator.maybePop() : null,
              ),
              Expanded(child: _body(context, state)),
            ],
          ),
        );
      },
    );
  }

  Widget _body(BuildContext context, OfficesUiState state) {
    final double bottom = AppSpacing.fabClearance + MediaQuery.paddingOf(context).bottom;
    if (state.isLoading) {
      return const SkeletonList(itemCount: 3, showAvatar: false, showTrailing: true);
    }
    final String? error = state.errorMessage;
    if (error != null && state.offices.isEmpty) {
      return ListView(
        padding: EdgeInsets.fromLTRB(AppSpacing.screenHorizontal, AppSpacing.xl, AppSpacing.screenHorizontal, bottom),
        children: <Widget>[
          WellbeingMessageState(
            title: 'No se pudieron cargar los espacios',
            message: error,
            actionLabel: 'Reintentar',
            onAction: _viewModel.retry,
          ),
        ],
      );
    }
    if (state.offices.isEmpty) {
      return ListView(
        padding: EdgeInsets.fromLTRB(AppSpacing.screenHorizontal, AppSpacing.xl, AppSpacing.screenHorizontal, bottom),
        children: <Widget>[
          WellbeingMessageState(
            icon: deviceIcon,
            title: 'Aún no hay espacios',
            message:
                'Registra un espacio de trabajo para empezar a monitorear su temperatura, iluminación y calidad del aire.',
            actionLabel: 'Nuevo espacio',
            onAction: _newOffice,
          ),
        ],
      );
    }
    return RefreshIndicator(
      onRefresh: _viewModel.retry,
      child: ListView(
        padding: EdgeInsets.fromLTRB(AppSpacing.screenHorizontal, AppSpacing.s, AppSpacing.screenHorizontal, bottom),
        children: <Widget>[
          if (error != null)
            const Padding(
              padding: EdgeInsets.only(bottom: AppSpacing.itemGap),
              child: StatusBanner(
                message: 'No se pudo actualizar. Mostrando el último dato disponible.',
                tone: BannerTone.warning,
              ),
            ),
          for (final OfficeStatus status in state.offices)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.itemGap),
              child: OfficeCard(status: status, onTap: () => _openOffice(status.office.id)),
            ),
        ],
      ),
    );
  }
}

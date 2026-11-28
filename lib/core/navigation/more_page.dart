import 'package:flutter/material.dart';
import 'package:flowboard/core/designsystem/component/flowboard_top_bar.dart';
import 'package:flowboard/core/designsystem/component/glass_card.dart';
import 'package:flowboard/core/designsystem/icon/flowboard_icons.dart';
import 'package:flowboard/core/designsystem/theme/app_spacing.dart';
import 'package:flowboard/core/di/injection.dart';
import 'package:flowboard/core/navigation/app_routes.dart';
import 'package:flowboard/core/session/current_employee_provider.dart';
import 'package:flowboard/core/session/user_role.dart';
import 'package:flowboard/features/iam/presentation/ui/components/account_quick_settings.dart';
import 'package:flowboard/features/notifications/presentation/ui/components/notifications_bell.dart';

/// "Más" tab of both roles, with the same sections as the native app.
///
/// HR finds the management modules, its own employee view and the general options. Employees find
/// their information (profile, record), their benefits, the organization chart, the notifications
/// and, at the end, "Mi cuenta": the payslip protection, the account screen and sign out.
class MorePage extends StatelessWidget {
  const MorePage({super.key});

  void _open(BuildContext context, String route) {
    Navigator.of(context).pushNamed(route);
  }

  List<Widget> _hrSections(BuildContext context) => <Widget>[
        _MoreSection(
          title: 'Gestión',
          items: <_MoreItemData>[
            _MoreItemData(FlowboardIcons.accountTree, 'Organización', 'Áreas, posiciones y organigrama',
                () => _open(context, AppRoutes.organization)),
            _MoreItemData(FlowboardIcons.article, 'Tipos de solicitud', 'Campos, adjuntos y descuento de saldo',
                () => _open(context, AppRoutes.requestTypes)),
            _MoreItemData(FlowboardIcons.gift, 'Beneficios', 'Catálogo, asignación y entregas',
                () => _open(context, AppRoutes.benefits)),
            _MoreItemData(FlowboardIcons.creditCard, 'Boletas y pagos', 'Carga, publicación y estado de depósito',
                () => _open(context, AppRoutes.payroll)),
            _MoreItemData(FlowboardIcons.favorite, 'Bienestar', 'Espacios, dispositivos e indicadores',
                () => _open(context, AppRoutes.wellbeing)),
          ],
        ),
        _MoreSection(
          title: 'Mi cuenta',
          items: <_MoreItemData>[
            _MoreItemData(FlowboardIcons.person, 'Mi perfil y autogestión', 'Ver mi información como colaborador',
                () => _open(context, AppRoutes.myProfile)),
            _MoreItemData(FlowboardIcons.article, 'Mis solicitudes', 'Vacaciones, permisos y licencias que pediste',
                () => _open(context, AppRoutes.myRequests)),
            _MoreItemData(FlowboardIcons.schedule, 'Mi asistencia', 'Marcar entrada y salida, y ver mis días',
                () => _open(context, AppRoutes.myAttendance)),
            _MoreItemData(FlowboardIcons.gift, 'Mis beneficios', 'Beneficios vigentes y entregados',
                () => _open(context, AppRoutes.myBenefits)),
            _MoreItemData(FlowboardIcons.calendar, 'Mi saldo de vacaciones', 'Días disponibles y movimientos',
                () => _open(context, AppRoutes.myVacationBalance)),
          ],
        ),
        _MoreSection(
          title: 'General',
          items: <_MoreItemData>[
            _MoreItemData(FlowboardIcons.notifications, 'Notificaciones', 'Solicitudes por aprobar y cambios en las tuyas',
                () => _open(context, AppRoutes.notifications),
                trailing: const UnreadNotificationsCount()),
            _MoreItemData(FlowboardIcons.palette, 'Apariencia', 'Fondo y efectos de movimiento',
                () => _open(context, AppRoutes.appearance)),
            _MoreItemData(FlowboardIcons.lock, 'Cuenta y seguridad', 'Contraseña, privacidad y cierre de sesión',
                () => _open(context, AppRoutes.account)),
          ],
        ),
      ];

  List<Widget> _employeeSections(BuildContext context) => <Widget>[
        _MoreSection(
          title: 'Mi información',
          items: <_MoreItemData>[
            _MoreItemData(FlowboardIcons.person, 'Mi perfil', 'Datos personales, contrato y puesto',
                () => _open(context, AppRoutes.myProfile)),
            _MoreItemData(FlowboardIcons.folder, 'Mi expediente', 'Documentos de tu legajo',
                () => _open(context, AppRoutes.myRecord)),
          ],
        ),
        _MoreSection(
          title: 'Beneficios',
          items: <_MoreItemData>[
            _MoreItemData(FlowboardIcons.gift, 'Mis beneficios', 'Beneficios vigentes y entregados',
                () => _open(context, AppRoutes.myBenefits)),
            _MoreItemData(FlowboardIcons.calendar, 'Mi saldo de vacaciones', 'Días disponibles y movimientos',
                () => _open(context, AppRoutes.myVacationBalance)),
          ],
        ),
        _MoreSection(
          title: 'Empresa',
          items: <_MoreItemData>[
            _MoreItemData(FlowboardIcons.accountTree, 'Organigrama', 'Quién es quién en cada área',
                () => _open(context, AppRoutes.organizationChart)),
          ],
        ),
        _MoreSection(
          title: 'General',
          items: <_MoreItemData>[
            _MoreItemData(FlowboardIcons.notifications, 'Notificaciones', 'Avisos de tus solicitudes, boletas y beneficios',
                () => _open(context, AppRoutes.notifications),
                trailing: const UnreadNotificationsCount()),
            _MoreItemData(FlowboardIcons.palette, 'Apariencia', 'Fondo y efectos de movimiento',
                () => _open(context, AppRoutes.appearance)),
          ],
        ),
        const AccountQuickSettings(),
      ];

  @override
  Widget build(BuildContext context) {
    final double bottomInset = MediaQuery.paddingOf(context).bottom;
    final bool isHr = getIt<CurrentEmployeeProvider>().currentRole() == UserRole.humanResources;
    return Scaffold(
      body: Column(
        children: <Widget>[
          const FlowboardTopBar(title: 'Más'),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.screenHorizontal,
                AppSpacing.xs,
                AppSpacing.screenHorizontal,
                AppSpacing.xl + 96 + bottomInset,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpacing.sectionGap,
                children: isHr ? _hrSections(context) : _employeeSections(context),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MoreItemData {
  const _MoreItemData(this.icon, this.title, this.subtitle, this.onTap, {this.trailing});

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  /// Widget before the chevron, such as the unread count of the notifications.
  final Widget? trailing;
}

/// Titled group of options shown inside a glass card.
class _MoreSection extends StatelessWidget {
  const _MoreSection({required this.title, required this.items});

  final String title;
  final List<_MoreItemData> items;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.s,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.only(left: AppSpacing.xs),
          child: Semantics(
            header: true,
            child: Text(
              title,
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
              for (int i = 0; i < items.length; i++) ...<Widget>[
                if (i > 0)
                  Padding(
                    padding: const EdgeInsets.only(left: 72, right: AppSpacing.l),
                    child: Divider(height: 1, color: scheme.outlineVariant.withValues(alpha: 0.5)),
                  ),
                _MoreItem(data: items[i]),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// One option: round icon, title, short description and a chevron.
class _MoreItem extends StatelessWidget {
  const _MoreItem({required this.data});

  final _MoreItemData data;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return InkWell(
      onTap: data.onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.l, vertical: 14),
        child: Row(
          spacing: AppSpacing.l,
          children: <Widget>[
            GlassIconBadge(icon: data.icon),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: <Widget>[
                  Text(data.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: theme.textTheme.bodyLarge),
                  Text(
                    data.subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            if (data.trailing != null) data.trailing!,
            Icon(FlowboardIcons.chevronRight, color: scheme.onSurfaceVariant),
          ],
        ),
      ),
    );
  }
}

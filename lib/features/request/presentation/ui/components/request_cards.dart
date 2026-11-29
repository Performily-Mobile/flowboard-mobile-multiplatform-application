import 'package:flutter/material.dart';
import 'package:flowboard/core/designsystem/component/flowboard_overflow_menu.dart';
import 'package:flowboard/core/designsystem/component/glass_card.dart';
import 'package:flowboard/core/designsystem/icon/flowboard_icons.dart';
import 'package:flowboard/core/designsystem/theme/app_colors.dart';
import 'package:flowboard/core/designsystem/theme/app_spacing.dart';
import 'package:flowboard/features/request/domain/entity/request.dart';
import 'package:flowboard/features/request/domain/entity/request_type.dart';
import 'package:flowboard/features/request/domain/valueobject/request_status.dart';
import 'package:flowboard/features/request/presentation/ui/components/request_colors.dart';
import 'package:flowboard/features/request/presentation/ui/components/request_common.dart';
import 'package:flowboard/features/request/presentation/ui/components/request_formatters.dart';

const EdgeInsets _cardPadding = EdgeInsets.all(AppSpacing.l);

/// Card of one of the viewer's own requests: type icon, type, period, a short detail and the status.
///
/// A request under review needs the employee, so it adds a row with "Responder" that opens the
/// detail where the information is sent.
class MyRequestCard extends StatelessWidget {
  /// Creates the card.
  const MyRequestCard({super.key, required this.request, required this.onTap});

  final Request request;
  final VoidCallback onTap;

  /// Icon of the request type, guessed from its name; the catalog is configured by HR.
  static IconData _typeIcon(String typeName) {
    final String name = typeName.toLowerCase();
    if (name.contains('vacacion')) return FlowboardIcons.beach;
    if (name.contains('reembolso') || name.contains('gasto') || name.contains('pago')) return FlowboardIcons.receipt;
    if (name.contains('hora') || name.contains('permiso')) return FlowboardIcons.schedule;
    if (name.contains('licencia') || name.contains('médic') || name.contains('medic')) return FlowboardIcons.eventBusy;
    return FlowboardIcons.article;
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final Color muted = scheme.onSurfaceVariant;
    final bool needsAnswer = request.status == RequestStatus.underReview;
    return GlassCard(
      onTap: onTap,
      padding: _cardPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.m,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.m,
            children: <Widget>[
              RequestIconCircle(icon: _typeIcon(request.requestTypeName)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: <Widget>[
                    Text(
                      request.requestTypeName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    Text(
                      RequestFormatters.shortPeriod(request.period),
                      style: theme.textTheme.bodyMedium?.copyWith(color: muted),
                    ),
                    Text(
                      RequestFormatters.myRequestDetail(request),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(color: muted),
                    ),
                  ],
                ),
              ),
              RequestStatusChip(status: request.status),
            ],
          ),
          if (needsAnswer)
            Container(
              padding: const EdgeInsets.fromLTRB(AppSpacing.m, AppSpacing.xs, AppSpacing.xs, AppSpacing.xs),
              decoration: BoxDecoration(color: RequestColors.underReview, borderRadius: BorderRadius.circular(12)),
              child: Row(
                spacing: AppSpacing.s,
                children: <Widget>[
                  const Icon(FlowboardIcons.rateReview, size: 18, color: AppColors.onPrimaryContainer),
                  Expanded(
                    child: Text(
                      RequestFormatters.reviewNote(request),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(color: AppColors.onPrimaryContainer),
                    ),
                  ),
                  TextButton(onPressed: onTap, child: const Text('Responder')),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Card of a request waiting for the decision of the viewer, with quick reject and approve buttons.
class ApprovalCard extends StatelessWidget {
  /// Creates the card; [canResolve] false hides the buttons because the request is the viewer's own.
  const ApprovalCard({
    super.key,
    required this.request,
    required this.isProcessing,
    required this.canResolve,
    required this.onTap,
    required this.onReject,
    required this.onApprove,
  });

  final Request request;
  final bool isProcessing;
  final bool canResolve;
  final VoidCallback onTap;
  final VoidCallback onReject;
  final VoidCallback onApprove;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Color muted = theme.colorScheme.onSurfaceVariant;
    return GlassCard(
      onTap: onTap,
      padding: _cardPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.m,
        children: <Widget>[
          Row(
            spacing: AppSpacing.m,
            children: <Widget>[
              RequestAvatar(name: request.requesterName),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: <Widget>[
                    Text(
                      RequestFormatters.shortName(request.requesterName),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w500),
                    ),
                    Text(
                      RequestFormatters.approvalSummary(request),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(color: muted),
                    ),
                    Text(
                      RequestFormatters.sentAgo(request.submittedAt),
                      style: theme.textTheme.bodySmall?.copyWith(color: muted),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            spacing: AppSpacing.s,
            children: <Widget>[
              if (!canResolve)
                Flexible(
                  child: Text(
                    'Es tu solicitud: no puedes resolverla tú.',
                    style: theme.textTheme.bodySmall?.copyWith(color: muted),
                  ),
                )
              else if (isProcessing)
                const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2))
              else ...<Widget>[
                OutlinedButton(onPressed: onReject, child: const Text('Rechazar')),
                FilledButton(onPressed: onApprove, child: const Text('Aprobar')),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

/// Card of a request of any employee: requester, type, dates, approver and status.
///
/// The type and the dates go on separate lines, so a long type ("Día libre por cumpleaños") never
/// hides the dates, and the status chip sits at the top next to the name to leave the lines below
/// the whole width of the card.
class RequestListRow extends StatelessWidget {
  /// Creates the card.
  const RequestListRow({super.key, required this.request, required this.onTap});

  final Request request;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Color muted = theme.colorScheme.onSurfaceVariant;
    return GlassCard(
      onTap: onTap,
      padding: _cardPadding,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.m,
        children: <Widget>[
          RequestAvatar(name: request.requesterName),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: <Widget>[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: AppSpacing.s,
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        RequestFormatters.shortName(request.requesterName),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w500),
                      ),
                    ),
                    RequestStatusChip(status: request.status),
                  ],
                ),
                Text(
                  request.requestTypeName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(color: muted),
                ),
                Text(
                  RequestFormatters.shortRange(request.period),
                  style: theme.textTheme.bodyMedium?.copyWith(color: muted),
                ),
                Text(
                  RequestFormatters.approverLine(request),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(color: muted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Card of a request type of the catalog, with its status and a menu to toggle or delete it.
class RequestTypeRow extends StatelessWidget {
  /// Creates the card.
  const RequestTypeRow({super.key, required this.type, required this.onToggleStatus, required this.onDelete});

  final RequestType type;
  final VoidCallback onToggleStatus;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return GlassCard(
      padding: const EdgeInsets.fromLTRB(AppSpacing.l, AppSpacing.m, AppSpacing.xs, AppSpacing.m),
      child: Row(
        spacing: AppSpacing.m,
        children: <Widget>[
          const RequestIconCircle(icon: FlowboardIcons.article),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: <Widget>[
                Text(
                  type.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w500),
                ),
                Text(
                  RequestFormatters.typeCatalogDetail(type),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
          RequestChip(
            text: type.active ? 'Activo' : 'Inactivo',
            containerColor: type.active ? RequestColors.typeActive : RequestColors.typeInactive,
          ),
          FlowboardOverflowMenu(
            tooltip: 'Opciones de ${type.name}',
            actions: <FlowboardMenuAction>[
              FlowboardMenuAction(label: type.active ? 'Desactivar' : 'Activar', onSelected: onToggleStatus),
              FlowboardMenuAction(label: 'Eliminar', destructive: true, onSelected: onDelete),
            ],
          ),
        ],
      ),
    );
  }
}

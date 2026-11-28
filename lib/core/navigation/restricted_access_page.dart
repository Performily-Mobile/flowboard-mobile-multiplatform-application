import 'package:flutter/material.dart';
import 'package:flowboard/core/designsystem/component/flowboard_top_bar.dart';
import 'package:flowboard/core/designsystem/icon/flowboard_icons.dart';
import 'package:flowboard/core/designsystem/theme/app_spacing.dart';
import 'package:flowboard/core/di/injection.dart';
import 'package:flowboard/core/navigation/app_routes.dart';
import 'package:flowboard/core/navigation/tab_switcher.dart';

/// Shown when an employee reaches a screen that only HR staff can open, such as another person's
/// file. It explains why and offers the way back to their own information.
class RestrictedAccessPage extends StatelessWidget {
  /// Creates the page.
  const RestrictedAccessPage({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final NavigatorState navigator = Navigator.of(context);
    return Scaffold(
      body: Column(
        children: <Widget>[
          FlowboardTopBar(title: 'Acceso restringido', onBack: navigator.canPop() ? () => navigator.maybePop() : null),
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl, vertical: AppSpacing.xl),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: AppSpacing.m,
                    children: <Widget>[
                      Center(
                        child: Container(
                          width: 88,
                          height: 88,
                          decoration: BoxDecoration(shape: BoxShape.circle, color: scheme.primaryContainer),
                          child: Icon(FlowboardIcons.lock, size: 40, color: scheme.onPrimaryContainer),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.s),
                      Semantics(
                        header: true,
                        child: Text(
                          'No tienes acceso a esta información',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w600),
                        ),
                      ),
                      Text(
                        'Solo puedes consultar tu propia información laboral. El acceso a otros colaboradores '
                        'está restringido por rol.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyLarge?.copyWith(color: scheme.onSurfaceVariant),
                      ),
                      const SizedBox(height: AppSpacing.l),
                      FilledButton(
                        onPressed: () => navigator.pushReplacementNamed(AppRoutes.myProfile),
                        style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                        child: const Text('Ir a mi perfil'),
                      ),
                      TextButton(
                        onPressed: () {
                          navigator.popUntil((Route<dynamic> route) => route.isFirst);
                          getIt<TabSwitcher>().switchTo(AppRoutes.home);
                        },
                        child: const Text('Volver al inicio'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

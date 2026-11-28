import 'package:flutter/material.dart';
import 'package:flowboard/core/designsystem/component/flowboard_logo.dart';
import 'package:flowboard/core/designsystem/component/flowboard_top_bar.dart';
import 'package:flowboard/core/designsystem/component/glass_card.dart';
import 'package:flowboard/core/designsystem/component/glass_dialog.dart';
import 'package:flowboard/core/designsystem/icon/flowboard_icons.dart';
import 'package:flowboard/core/designsystem/theme/app_colors.dart';
import 'package:flowboard/core/designsystem/theme/app_spacing.dart';
import 'package:flowboard/core/di/injection.dart';
import 'package:flowboard/features/iam/presentation/state/login_ui_state.dart';
import 'package:flowboard/features/iam/presentation/ui/components/iam_common.dart';
import 'package:flowboard/features/iam/presentation/ui/components/iam_fields.dart';
import 'package:flowboard/features/iam/presentation/ui/navigation/iam_navigation.dart';
import 'package:flowboard/features/iam/presentation/viewmodel/login_view_model.dart';

/// Sign-in screen with the corporate e-mail and the password, and the page that explains how to
/// recover the access. When the sign in works the app leaves this screen by itself.
class LoginScreen extends StatefulWidget {
  /// Creates the screen.
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  late final LoginViewModel _viewModel = getIt<LoginViewModel>();

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_viewModel.state.canSubmit) return;
    FocusScope.of(context).unfocus();
    _viewModel.submit();
  }

  void _openLanguageInfo() {
    showGlassDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) => GlassDialog(
        title: 'Idioma de la aplicación',
        content: const Text(
          'La traducción completa al inglés todavía no está disponible. La aplicación permanece en español.',
        ),
        actions: <Widget>[
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(), child: const Text('Entendido')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _viewModel,
      builder: (BuildContext context, Widget? child) {
        final LoginUiState state = _viewModel.state;
        return PopScope(
          canPop: !state.isRecoveryVisible,
          onPopInvokedWithResult: (bool didPop, Object? result) {
            if (!didPop) _viewModel.hideRecovery();
          },
          child: Scaffold(
            body: state.isRecoveryVisible
                ? _RecoveryPage(onBack: _viewModel.hideRecovery)
                : _LoginForm(
                    state: state,
                    viewModel: _viewModel,
                    onSubmit: _submit,
                    onLanguage: _openLanguageInfo,
                    onLegal: () => Navigator.of(context).pushNamed(IamRoutes.legal),
                  ),
          ),
        );
      },
    );
  }
}

/// Centered sign-in, minimal: the logo in a soft circle, the title, the two filled pill fields, the
/// "Ingresar" button and the language and legal links at the bottom.
///
/// Heuristics applied: one primary action with the strongest weight on the screen, visible labels
/// in the fields (not placeholders), 52 dp touch targets, errors next to the form, a quiet secondary
/// link for the password, nothing disabled that cannot be used, and a 420 dp column so it stays
/// balanced on tablets. The content is centered and scrolls when the keyboard opens.
class _LoginForm extends StatelessWidget {
  const _LoginForm({
    required this.state,
    required this.viewModel,
    required this.onSubmit,
    required this.onLanguage,
    required this.onLegal,
  });

  final LoginUiState state;
  final LoginViewModel viewModel;
  final VoidCallback onSubmit;
  final VoidCallback onLanguage;
  final VoidCallback onLegal;

  static const double _maxWidth = 420;
  static const double _controlHeight = 56;

  /// Filled pill fields without outline, like the guide; the border only appears on focus or error.
  static ThemeData _fieldTheme(ThemeData theme) {
    final ColorScheme scheme = theme.colorScheme;
    final Color fill = theme.brightness == Brightness.dark ? scheme.surfaceContainerHigh : Colors.white;
    const BorderRadius radius = BorderRadius.all(Radius.circular(_controlHeight / 2));
    OutlineInputBorder border(Color color, double width) => OutlineInputBorder(
          borderRadius: radius,
          borderSide: width == 0 ? BorderSide.none : BorderSide(color: color, width: width),
        );
    return theme.copyWith(
      inputDecorationTheme: theme.inputDecorationTheme.copyWith(
        filled: true,
        fillColor: fill,
        contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl, vertical: 18),
        border: border(Colors.transparent, 0),
        enabledBorder: border(Colors.transparent, 0),
        disabledBorder: border(Colors.transparent, 0),
        focusedBorder: border(scheme.primary, 1.5),
        errorBorder: border(scheme.error, 1),
        focusedErrorBorder: border(scheme.error, 1.5),
        prefixIconColor: scheme.onSurfaceVariant,
        suffixIconColor: scheme.onSurfaceVariant,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final Color muted = scheme.onSurfaceVariant;
    final String? errorMessage = state.errorMessage;
    return SafeArea(
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenHorizontal),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: _maxWidth),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      const SizedBox(height: AppSpacing.xxl),
                      const _BrandMark(),
                      const SizedBox(height: AppSpacing.xl),
                      Semantics(
                        header: true,
                        child: Text(
                          'Iniciar sesión',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w600),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.s),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
                        child: Text(
                          'Ingresa con el correo y la contraseña que te envió Recursos Humanos.',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium?.copyWith(color: muted),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xxl),
                      if (errorMessage != null) ...<Widget>[
                        IamBanner(text: errorMessage),
                        const SizedBox(height: AppSpacing.l),
                      ],
                      if (state.isBiometricEnabled && state.isBiometricAvailable) ...<Widget>[
                        _BiometricButton(
                          height: _controlHeight,
                          enabled: state.canUseBiometric,
                          onPressed: viewModel.submitBiometric,
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: AppSpacing.l),
                          child: Row(
                            spacing: AppSpacing.m,
                            children: <Widget>[
                              const Expanded(child: Divider()),
                              Text('o con tu contraseña', style: theme.textTheme.bodySmall?.copyWith(color: muted)),
                              const Expanded(child: Divider()),
                            ],
                          ),
                        ),
                      ],
                      Theme(
                        data: _fieldTheme(theme),
                        child: AutofillGroup(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            spacing: AppSpacing.m,
                            children: <Widget>[
                              IamTextField(
                                label: 'Correo corporativo',
                                value: state.username,
                                onValueChange: viewModel.onUsernameChange,
                                icon: FlowboardIcons.person,
                                keyboardType: TextInputType.emailAddress,
                                autofillHints: const <String>[AutofillHints.username, AutofillHints.email],
                                textInputAction: TextInputAction.next,
                                enabled: !state.isSubmitting,
                              ),
                              IamPasswordField(
                                label: 'Contraseña',
                                value: state.password,
                                onValueChange: viewModel.onPasswordChange,
                                isVisible: state.isPasswordVisible,
                                onToggleVisibility: viewModel.togglePasswordVisibility,
                                autofillHints: const <String>[AutofillHints.password],
                                textInputAction: TextInputAction.done,
                                onSubmitted: (_) => onSubmit(),
                                enabled: !state.isSubmitting,
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (state.canOfferBiometric) ...<Widget>[
                        const SizedBox(height: AppSpacing.m),
                        _EnableBiometricTile(
                          value: state.enableBiometric,
                          enabled: !state.isSubmitting,
                          onChanged: viewModel.toggleEnableBiometric,
                        ),
                      ],
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: state.isSubmitting ? null : viewModel.showRecovery,
                          style: TextButton.styleFrom(foregroundColor: muted),
                          child: const Text('¿Olvidaste tu contraseña?'),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.m),
                      _PrimaryPillButton(
                        height: _controlHeight,
                        enabled: state.canSubmit,
                        isLoading: state.isSubmitting,
                        secondary: state.isBiometricEnabled && state.isBiometricAvailable,
                        onPressed: onSubmit,
                      ),
                      const SizedBox(height: AppSpacing.xxl + AppSpacing.l),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          TextButton(
                            onPressed: onLanguage,
                            style: TextButton.styleFrom(foregroundColor: muted),
                            child: const Text('Español'),
                          ),
                          Text('·', style: theme.textTheme.bodyMedium?.copyWith(color: muted)),
                          TextButton(onPressed: onLegal, child: const Text('Términos y privacidad')),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.l),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Logo of the app inside a soft tinted circle, as in the guide; the logo keeps its own drawing.
class _BrandMark extends StatelessWidget {
  const _BrandMark();

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Semantics(
      label: 'Flowboard',
      image: true,
      child: Center(
        child: Container(
          width: 96,
          height: 96,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: scheme.brightness == Brightness.dark
                ? scheme.primaryContainer.withValues(alpha: 0.35)
                : AppColors.primaryContainer,
          ),
          child: const FlowboardLogo(size: 48),
        ),
      ),
    );
  }
}

/// Main pill button with a soft shadow of the primary color while it can be pressed; it shows a
/// spinner and "Ingresando…" while the sign-in runs.
class _PrimaryPillButton extends StatelessWidget {
  const _PrimaryPillButton({
    required this.height,
    required this.enabled,
    required this.isLoading,
    required this.onPressed,
    this.secondary = false,
  });

  final double height;
  final bool enabled;
  final bool isLoading;
  final VoidCallback onPressed;

  /// True when "Ingresar con huella" is the main action: this button turns tonal, so the screen
  /// keeps one primary action.
  final bool secondary;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool active = (enabled || isLoading) && !secondary;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(height / 2),
        boxShadow: active
            ? <BoxShadow>[
                BoxShadow(
                  color: scheme.primary.withValues(alpha: 0.28),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ]
            : const <BoxShadow>[],
      ),
      child: FilledButton(
        onPressed: enabled ? onPressed : null,
        style: FilledButton.styleFrom(
          minimumSize: Size.fromHeight(height),
          shape: const StadiumBorder(),
          backgroundColor: secondary ? scheme.secondaryContainer : null,
          foregroundColor: secondary ? scheme.onSecondaryContainer : null,
          disabledBackgroundColor: isLoading ? scheme.primary : null,
          disabledForegroundColor: isLoading ? scheme.onPrimary : null,
          textStyle: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
        child: isLoading
            ? Row(
                mainAxisSize: MainAxisSize.min,
                spacing: AppSpacing.s,
                children: <Widget>[
                  SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2, color: scheme.onPrimary),
                  ),
                  const Text('Ingresando…'),
                ],
              )
            : const Text('Ingresar'),
      ),
    );
  }
}

/// "Ingresar con huella": the main action once the fingerprint sign-in is enabled.
class _BiometricButton extends StatelessWidget {
  const _BiometricButton({required this.height, required this.enabled, required this.onPressed});

  final double height;
  final bool enabled;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(height / 2),
        boxShadow: enabled
            ? <BoxShadow>[
                BoxShadow(color: scheme.primary.withValues(alpha: 0.28), blurRadius: 18, offset: const Offset(0, 8)),
              ]
            : const <BoxShadow>[],
      ),
      child: FilledButton.icon(
        onPressed: enabled ? onPressed : null,
        style: FilledButton.styleFrom(
          minimumSize: Size.fromHeight(height),
          shape: const StadiumBorder(),
          textStyle: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
        icon: const Icon(Icons.fingerprint, size: 24),
        label: const Text('Ingresar con huella'),
      ),
    );
  }
}

/// Switch "Activar ingreso con huella", offered while signing in with the password on a phone
/// that reads fingerprints.
class _EnableBiometricTile extends StatelessWidget {
  const _EnableBiometricTile({required this.value, required this.enabled, required this.onChanged});

  final bool value;
  final bool enabled;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Material(
      color: theme.brightness == Brightness.dark ? scheme.surfaceContainerHigh : Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: enabled ? onChanged : null,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.l, AppSpacing.s, AppSpacing.s, AppSpacing.s),
          child: Row(
            spacing: AppSpacing.m,
            children: <Widget>[
              Icon(Icons.fingerprint, color: scheme.primary),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: <Widget>[
                    Text('Activar ingreso con huella', style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w500)),
                    Text(
                      'La próxima vez entra sin escribir tu contraseña',
                      style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              Switch(value: value, onChanged: enabled ? (bool _) => onChanged() : null),
            ],
          ),
        ),
      ),
    );
  }
}

/// Explains that the HR staff resets the password with a temporary one.
class _RecoveryPage extends StatelessWidget {
  const _RecoveryPage({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Color muted = theme.colorScheme.onSurfaceVariant;
    return Column(
      children: <Widget>[
        FlowboardTopBar(title: 'Recuperar acceso', onBack: onBack),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenHorizontal,
              AppSpacing.xxl,
              AppSpacing.screenHorizontal,
              AppSpacing.xl,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.xl,
              children: <Widget>[
                const Icon(FlowboardIcons.lock, size: 56, color: AppColors.primary),
                Text(
                  'Recursos Humanos restablece tu contraseña',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall,
                ),
                Text(
                  'Por seguridad, el personal de RR. HH. genera una contraseña temporal que llega a tu correo '
                  'corporativo. Al ingresar con ella se te pedirá crear una nueva.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyLarge?.copyWith(color: muted),
                ),
                GlassCard(
                  padding: const EdgeInsets.all(AppSpacing.l),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: AppSpacing.xs,
                    children: <Widget>[
                      Text('Contacto de Recursos Humanos', style: theme.textTheme.titleSmall),
                      Text(
                        'Solicita el contacto oficial a tu organización.',
                        style: theme.textTheme.bodyMedium?.copyWith(color: muted),
                      ),
                    ],
                  ),
                ),
                FilledButton(onPressed: onBack, child: const Text('Volver a iniciar sesión')),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

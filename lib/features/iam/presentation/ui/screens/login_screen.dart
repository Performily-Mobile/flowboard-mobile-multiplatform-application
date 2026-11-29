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

class _LoginScreenState extends State<LoginScreen> with SingleTickerProviderStateMixin {
  late final LoginViewModel _viewModel = getIt<LoginViewModel>();

  /// True once the intro played in this run of the app; signing out later shows the form at once.
  static bool _introShown = false;

  late final AnimationController _intro = AnimationController(vsync: this, duration: _IntroTimeline.duration);
  final GlobalKey _brandKey = GlobalKey();
  bool _playIntro = false;
  Offset _introOffset = Offset.zero;

  @override
  void initState() {
    super.initState();
    if (_introShown) {
      _intro.value = 1;
    } else {
      _introShown = true;
      _playIntro = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => _startIntro());
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context) && _intro.value < 1) {
      _intro.stop();
      _intro.value = 1;
    }
  }

  @override
  void dispose() {
    _intro.dispose();
    _viewModel.dispose();
    super.dispose();
  }

  /// Measures how far the logo is from the center of the screen, so it starts there alone, and
  /// plays the intro.
  void _startIntro() {
    if (!mounted) return;
    final RenderObject? object = _brandKey.currentContext?.findRenderObject();
    if (object is! RenderBox || !object.hasSize) {
      _intro.value = 1;
      return;
    }
    final Offset brandCenter = object.localToGlobal(object.size.center(Offset.zero));
    final Offset screenCenter = MediaQuery.sizeOf(context).center(Offset.zero);
    setState(() => _introOffset = screenCenter - brandCenter);
    _intro.forward();
  }

  /// A tap while the logo is alone jumps to the moment it moves up.
  void _skipIntro() {
    if (_intro.value < _IntroTimeline.travelStart) _intro.forward(from: _IntroTimeline.travelStart);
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
                : AnimatedBuilder(
                    animation: _intro,
                    child: _LoginForm(
                      state: state,
                      viewModel: _viewModel,
                      onSubmit: _submit,
                      onLanguage: _openLanguageInfo,
                      onLegal: () => Navigator.of(context).pushNamed(IamRoutes.legal),
                      intro: _playIntro ? _intro : null,
                      introOffset: _introOffset,
                      brandKey: _brandKey,
                    ),
                    builder: (BuildContext context, Widget? child) {
                      final bool splash = _intro.value < _IntroTimeline.travelStart;
                      return GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: splash ? _skipIntro : null,
                        child: IgnorePointer(ignoring: splash, child: child),
                      );
                    },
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
    required this.brandKey,
    this.intro,
    this.introOffset = Offset.zero,
  });

  final LoginUiState state;
  final LoginViewModel viewModel;
  final VoidCallback onSubmit;
  final VoidCallback onLanguage;
  final VoidCallback onLegal;

  /// Key of the logo, used to measure where it rests.
  final GlobalKey brandKey;

  /// Progress of the opening intro, or null when the form shows without it.
  final Animation<double>? intro;

  /// Distance from the resting logo to the center of the screen, where the intro starts.
  final Offset introOffset;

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
                      _BrandMark(key: brandKey, intro: intro, introOffset: introOffset),
                      const SizedBox(height: AppSpacing.xl),
                      _IntroReveal(
                        animation: intro,
                        index: 0,
                        child: Semantics(
                          header: true,
                          child: Text(
                            'Iniciar sesión',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.s),
                      _IntroReveal(
                        animation: intro,
                        index: 1,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
                          child: Text(
                            'Ingresa con el correo y la contraseña que te envió Recursos Humanos.',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium?.copyWith(color: muted),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xxl),
                      if (errorMessage != null) ...<Widget>[
                        _IntroReveal(animation: intro, index: 2, child: IamBanner(text: errorMessage)),
                        const SizedBox(height: AppSpacing.l),
                      ],
                      if (state.isBiometricEnabled && state.isBiometricAvailable) ...<Widget>[
                        _IntroReveal(
                          animation: intro,
                          index: 2,
                          child: _BiometricButton(
                            height: _controlHeight,
                            enabled: state.canUseBiometric,
                            onPressed: viewModel.submitBiometric,
                          ),
                        ),
                        _IntroReveal(
                          animation: intro,
                          index: 2,
                          child: Padding(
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
                        ),
                      ],
                      _IntroReveal(
                        animation: intro,
                        index: 2,
                        child: Theme(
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
                      ),
                      if (state.canOfferBiometric) ...<Widget>[
                        const SizedBox(height: AppSpacing.m),
                        _IntroReveal(
                          animation: intro,
                          index: 3,
                          child: _EnableBiometricTile(
                            value: state.enableBiometric,
                            enabled: !state.isSubmitting,
                            onChanged: viewModel.toggleEnableBiometric,
                          ),
                        ),
                      ],
                      _IntroReveal(
                        animation: intro,
                        index: 3,
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: state.isSubmitting ? null : viewModel.showRecovery,
                            style: TextButton.styleFrom(foregroundColor: muted),
                            child: const Text('¿Olvidaste tu contraseña?'),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.m),
                      _IntroReveal(
                        animation: intro,
                        index: 4,
                        child: _PrimaryPillButton(
                          height: _controlHeight,
                          enabled: state.canSubmit,
                          isLoading: state.isSubmitting,
                          secondary: state.isBiometricEnabled && state.isBiometricAvailable,
                          onPressed: onSubmit,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xxl + AppSpacing.l),
                      _IntroReveal(
                        animation: intro,
                        index: 5,
                        child: Row(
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

/// Timing of the opening intro, 2.45 s in all: the logo appears alone in the center, its three bars
/// grow in order, the soft circle lights up, the logo moves up to its place and then the rest of
/// the form comes in, one block after another.
abstract final class _IntroTimeline {
  static const Duration duration = Duration(milliseconds: 2450);
  static const double _total = 2450;

  /// Smooth deceleration used for arrivals.
  static const Cubic _arrive = Cubic(0.2, 0.8, 0.2, 1);

  /// The blue square fades and scales in.
  static const Interval tile = Interval(0, 360 / _total, curve: _arrive);

  /// The soft circle behind the logo lights up once the bars are drawn.
  static const Interval halo = Interval(900 / _total, 1420 / _total, curve: Curves.easeOutCubic);

  /// Moment the logo leaves the center.
  static const double travelStart = 1550 / _total;

  /// The logo moves from the center to its place above the title.
  static const Interval travel = Interval(travelStart, 2200 / _total, curve: _arrive);

  /// Bar [index] (0 is the top one) grows from the left, 120 ms after the previous one, with a
  /// light bounce.
  static Interval bar(int index) {
    final double start = 380 + 120.0 * index;
    return Interval(start / _total, (start + 420) / _total, curve: Curves.easeOutBack);
  }

  /// Block [index] of the form rises in, 50 ms after the previous one, once the logo is moving.
  static Interval reveal(int index) {
    final double start = 1730 + 50.0 * index;
    return Interval(start / _total, (start + 420) / _total, curve: _arrive);
  }
}

/// Fades [child] in while it rises 14 dp, at its turn [index] of the intro; without [animation] it
/// shows [child] as it is.
class _IntroReveal extends StatelessWidget {
  const _IntroReveal({required this.animation, required this.index, required this.child});

  final Animation<double>? animation;
  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final Animation<double>? progress = animation;
    if (progress == null) return child;
    final Interval interval = _IntroTimeline.reveal(index);
    return AnimatedBuilder(
      animation: progress,
      child: child,
      builder: (BuildContext context, Widget? child) {
        final double t = interval.transform(progress.value);
        if (t >= 1) return child!;
        return Opacity(
          opacity: t.clamp(0.0, 1.0),
          child: Transform.translate(offset: Offset(0, 14 * (1 - t)), child: child),
        );
      },
    );
  }
}

/// Logo of the app inside a soft tinted circle, as in the guide; the logo keeps its own drawing.
///
/// With [intro], the logo starts alone in the center of the screen ([introOffset] away from its
/// place) and 1.4 times larger, draws its bars one by one, and then moves up and shrinks to rest
/// above the title.
class _BrandMark extends StatelessWidget {
  const _BrandMark({super.key, this.intro, this.introOffset = Offset.zero});

  final Animation<double>? intro;
  final Offset introOffset;

  static const double _circleSize = 96;
  static const double _logoSize = 48;
  static const double _splashScale = 1.4;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final Color circleColor = scheme.brightness == Brightness.dark
        ? scheme.primaryContainer.withValues(alpha: 0.35)
        : AppColors.primaryContainer;
    final Animation<double>? progress = intro;
    return Semantics(
      label: 'Flowboard',
      image: true,
      child: Center(
        child: progress == null
            ? Container(
                width: _circleSize,
                height: _circleSize,
                alignment: Alignment.center,
                decoration: BoxDecoration(shape: BoxShape.circle, color: circleColor),
                child: const FlowboardLogo(size: _logoSize),
              )
            : AnimatedBuilder(
                animation: progress,
                builder: (BuildContext context, Widget? child) {
                  final double v = progress.value;
                  final double tile = _IntroTimeline.tile.transform(v);
                  final double halo = _IntroTimeline.halo.transform(v);
                  final double travel = _IntroTimeline.travel.transform(v);
                  final double scale = _splashScale - (_splashScale - 1) * travel;
                  return Transform.translate(
                    offset: introOffset * (1 - travel),
                    child: Transform.scale(
                      scale: scale,
                      child: SizedBox.square(
                        dimension: _circleSize,
                        child: Stack(
                          alignment: Alignment.center,
                          children: <Widget>[
                            Opacity(
                              opacity: halo.clamp(0.0, 1.0),
                              child: Transform.scale(
                                scale: 0.55 + 0.45 * halo,
                                child: DecoratedBox(
                                  decoration: BoxDecoration(shape: BoxShape.circle, color: circleColor),
                                  child: const SizedBox.expand(),
                                ),
                              ),
                            ),
                            Opacity(
                              opacity: tile.clamp(0.0, 1.0),
                              child: Transform.scale(
                                scale: 0.82 + 0.18 * tile,
                                child: FlowboardLogo(
                                  size: _logoSize,
                                  barProgress: <double>[
                                    _IntroTimeline.bar(0).transform(v),
                                    _IntroTimeline.bar(1).transform(v),
                                    _IntroTimeline.bar(2).transform(v),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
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

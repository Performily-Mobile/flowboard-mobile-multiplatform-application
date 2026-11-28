const Object _keep = Object();

/// State of the sign-in screen.
class LoginUiState {
  /// Creates the state.
  const LoginUiState({
    this.username = '',
    this.password = '',
    this.isPasswordVisible = false,
    this.isSubmitting = false,
    this.errorMessage,
    this.isRecoveryVisible = false,
    this.isBiometricAvailable = false,
    this.isBiometricEnabled = false,
    this.enableBiometric = false,
  });

  final String username;
  final String password;
  final bool isPasswordVisible;
  final bool isSubmitting;
  final String? errorMessage;

  /// True while the "recover access" page is shown instead of the form.
  final bool isRecoveryVisible;

  /// True when the device can read a fingerprint.
  final bool isBiometricAvailable;

  /// True when the fingerprint sign-in is already enabled: "Ingresar con huella" is shown.
  final bool isBiometricEnabled;

  /// Switch "Activar ingreso con huella" of the password sign-in.
  final bool enableBiometric;

  /// The switch is offered when the device has a fingerprint and the sign-in is not enabled yet.
  bool get canOfferBiometric => isBiometricAvailable && !isBiometricEnabled;

  /// "Ingresar con huella" is offered when it is enabled and the device still reads fingerprints.
  bool get canUseBiometric => isBiometricAvailable && isBiometricEnabled && !isSubmitting;

  /// True when both fields are filled and no request is running.
  bool get canSubmit => username.trim().isNotEmpty && password.isNotEmpty && !isSubmitting;

  /// Copy with the given values replaced.
  LoginUiState copyWith({
    String? username,
    String? password,
    bool? isPasswordVisible,
    bool? isSubmitting,
    Object? errorMessage = _keep,
    bool? isRecoveryVisible,
    bool? isBiometricAvailable,
    bool? isBiometricEnabled,
    bool? enableBiometric,
  }) {
    return LoginUiState(
      username: username ?? this.username,
      password: password ?? this.password,
      isPasswordVisible: isPasswordVisible ?? this.isPasswordVisible,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      errorMessage: identical(errorMessage, _keep) ? this.errorMessage : errorMessage as String?,
      isRecoveryVisible: isRecoveryVisible ?? this.isRecoveryVisible,
      isBiometricAvailable: isBiometricAvailable ?? this.isBiometricAvailable,
      isBiometricEnabled: isBiometricEnabled ?? this.isBiometricEnabled,
      enableBiometric: enableBiometric ?? this.enableBiometric,
    );
  }
}

import 'package:flowboard/core/domain/employee_id.dart';
import 'package:flowboard/core/session/current_employee_provider.dart';
import 'package:flowboard/features/iam/application/session/session_manager.dart';
import 'package:flowboard/features/iam/domain/entity/auth_session.dart';
import 'package:flowboard/features/iam/domain/repository/session_store.dart';
import 'package:flowboard/features/iam/domain/valueobject/account_role.dart';

/// Session store kept in memory, used instead of the secure storage of the device.
class FakeSessionStore implements SessionStore {
  AuthSession? saved;

  @override
  Future<AuthSession?> read() async => saved;

  @override
  Future<void> save(AuthSession session) async {
    saved = session;
  }

  @override
  Future<void> clear() async {
    saved = null;
  }
}

/// Provider of the current employee with a session started for [employeeId].
Future<CurrentEmployeeProvider> signedInAs(int employeeId, {AccountRole role = AccountRole.employee}) async {
  final SessionManager sessionManager = SessionManager(store: FakeSessionStore());
  await sessionManager.start(
    AuthSession(
      token: 'test-token',
      role: role,
      employeeId: EmployeeId(employeeId),
      mustChangePassword: false,
      username: 'colaborador@flowboard.pe',
    ),
  );
  return CurrentEmployeeProvider(sessionManager: sessionManager);
}

/// Provider of the current employee when nobody signed in.
CurrentEmployeeProvider signedOut() {
  return CurrentEmployeeProvider(sessionManager: SessionManager(store: FakeSessionStore()));
}

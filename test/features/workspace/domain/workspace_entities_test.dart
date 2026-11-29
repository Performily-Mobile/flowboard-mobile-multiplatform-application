import 'package:flowboard/core/domain/employee_id.dart';
import 'package:flowboard/core/domain/money.dart';
import 'package:flowboard/features/workspace/domain/entity/employee.dart';
import 'package:flowboard/features/workspace/domain/entity/position.dart';
import 'package:flowboard/features/workspace/domain/valueobject/employment_status.dart';
import 'package:flowboard/features/workspace/domain/valueobject/organization_chart.dart';
import 'package:flowboard/features/workspace/domain/valueobject/organization_chart_node.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/workspace_builders.dart';

/// Unit tests of the entities of Workspace: employee, area, position and organization chart.
void main() {
  group('Employee', () {
    test('an active employee is not terminated', () {
      final Employee employee = buildEmployee();

      expect(employee.isActive, isTrue);
      expect(employee.isTerminated, isFalse);
      expect(employee.termination, isNull);
    });

    test('a terminated employee keeps its termination details', () {
      final Employee employee = buildEmployee(status: EmploymentStatus.terminated);

      expect(employee.isTerminated, isTrue);
      expect(employee.isActive, isFalse);
      expect(employee.termination?.reason, 'Renuncia voluntaria');
    });

    test('tells who its direct manager is', () {
      final Employee employee = buildEmployee(directManagerId: 20);

      expect(employee.hasDirectManager, isTrue);
      expect(employee.isManagedBy(EmployeeId(20)), isTrue);
      expect(employee.isManagedBy(EmployeeId(21)), isFalse);
      expect(buildEmployee(directManagerId: null).hasDirectManager, isFalse);
    });

    test('jobDescription joins the position and the area', () {
      expect(buildEmployee(positionTitle: 'Analista', areaName: 'Finanzas').jobDescription, 'Analista · Finanzas');
    });
  });

  group('Area', () {
    test('an active area without active employees can be deactivated', () {
      expect(buildArea(activeEmployees: 0).canBeDeactivated, isTrue);
    });

    test('an area with active employees or already inactive cannot be deactivated', () {
      expect(buildArea(activeEmployees: 3).canBeDeactivated, isFalse);
      expect(buildArea(active: false).canBeDeactivated, isFalse);
    });

    test('two areas are the same when they have the same identifier', () {
      expect(buildArea(id: 1, name: 'Finanzas'), buildArea(id: 1, name: 'Contabilidad'));
      expect(buildArea(id: 1), isNot(buildArea(id: 2)));
    });
  });

  group('Position', () {
    test('belongs only to its area', () {
      final Position position = Position(
        id: 4,
        title: 'Analista',
        areaId: 1,
        areaName: 'Finanzas',
        referenceSalary: Money(amount: 3500),
        active: true,
      );

      expect(position.belongsTo(1), isTrue);
      expect(position.belongsTo(2), isFalse);
      expect(position.referenceSalary.currency, 'PEN');
    });
  });

  group('Organization chart', () {
    OrganizationChartNode node(int id, String name, [List<OrganizationChartNode> subordinates = const []]) {
      return OrganizationChartNode(
        employeeId: EmployeeId(id),
        fullName: name,
        positionTitle: 'Analista',
        areaName: 'Finanzas',
        subordinates: subordinates,
      );
    }

    test('a node shows the initials of the first two words of the name', () {
      expect(node(1, 'Ana María Torres').initials, 'AM');
      expect(node(2, 'luis  rojas').initials, 'LR');
    });

    test('a chart is empty only when it has no nodes and nobody pending', () {
      expect(const OrganizationChart(nodes: [], pendingReassignment: []).isEmpty, isTrue);
      expect(OrganizationChart(nodes: <OrganizationChartNode>[node(1, 'Ana Torres')], pendingReassignment: const [])
          .isEmpty, isFalse);
      expect(OrganizationChart(nodes: const [], pendingReassignment: <OrganizationChartNode>[node(2, 'Luis Rojas')])
          .isEmpty, isFalse);
    });

    test('a node keeps its direct reports', () {
      final OrganizationChartNode manager = node(20, 'Luis Rojas', <OrganizationChartNode>[node(10, 'Ana Torres')]);

      expect(manager.subordinates.single.fullName, 'Ana Torres');
    });
  });
}

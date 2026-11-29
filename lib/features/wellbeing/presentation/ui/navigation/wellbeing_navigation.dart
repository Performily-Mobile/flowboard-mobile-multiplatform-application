import 'package:flutter/widgets.dart';
import 'package:flowboard/core/navigation/app_routes.dart';
import 'package:flowboard/features/wellbeing/presentation/ui/screens/new_office_screen.dart';
import 'package:flowboard/features/wellbeing/presentation/ui/screens/office_detail_screen.dart';
import 'package:flowboard/features/wellbeing/presentation/ui/screens/offices_screen.dart';
import 'package:flowboard/features/wellbeing/presentation/ui/screens/reading_history_screen.dart';
import 'package:flowboard/features/wellbeing/presentation/ui/screens/thresholds_screen.dart';

/// Routes of the Wellbeing bounded context.
///
/// "Espacios" reuses the name of the core navigation. The new space form and the thresholds are
/// full-screen forms pushed on the root navigator, so the bottom bar is hidden while they are open.
class WellbeingRoutes {
  const WellbeingRoutes._();

  static const String offices = AppRoutes.wellbeing;
  static const String newOffice = '/new-office';
  static const String officeDetail = '/office-detail';
  static const String thresholds = '/office-thresholds';
  static const String readingHistory = '/office-reading-history';
}

/// Arguments of the screens of one space.
class OfficeArgs {
  /// Creates the arguments; [officeName] is shown in the top bar.
  const OfficeArgs({required this.officeId, this.officeName = ''});

  final int officeId;
  final String officeName;
}

/// Page builder of the Wellbeing routes, registered in the core route registry.
class WellbeingNavigation {
  const WellbeingNavigation._();

  /// Page of [settings], or null when the route does not belong to Wellbeing.
  static Widget? pageFor(RouteSettings settings) {
    final Object? arguments = settings.arguments;
    switch (settings.name) {
      case WellbeingRoutes.offices:
        return const OfficesScreen();
      case WellbeingRoutes.newOffice:
        return const NewOfficeScreen();
      case WellbeingRoutes.officeDetail:
        return OfficeDetailScreen(officeId: (arguments as OfficeArgs).officeId);
      case WellbeingRoutes.thresholds:
        final OfficeArgs args = arguments as OfficeArgs;
        return ThresholdsScreen(officeId: args.officeId, officeName: args.officeName);
      case WellbeingRoutes.readingHistory:
        final OfficeArgs args = arguments as OfficeArgs;
        return ReadingHistoryScreen(officeId: args.officeId, officeName: args.officeName);
    }
    return null;
  }
}

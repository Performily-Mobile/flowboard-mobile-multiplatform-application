import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flowboard/core/designsystem/appearance/appearance_scope.dart';
import 'package:flowboard/core/di/injection.dart';
import 'package:flowboard/core/navigation/flowboard_bottom_bar.dart';
import 'package:flowboard/core/navigation/tab_navigator.dart';
import 'package:flowboard/core/navigation/tab_switcher.dart';
import 'package:flowboard/core/navigation/top_level_destination.dart';
import 'package:flowboard/core/session/current_employee_provider.dart';

/// Root widget of the signed-in app: floating glass bottom bar by role plus one navigator per tab.
///
/// HR opens on the dashboard and employees on their home. Selecting a tab always shows its
/// first screen: the screens opened inside it are discarded. The tabs extend behind the bar, and
/// the bar height is added to their bottom padding so no content stays hidden.
///
/// With the motion effects on, the new tab slides in from the side of the tab it came from while
/// it fades in, so the movement of the bar and of the content match.
class FlowboardApp extends StatefulWidget {
  /// Creates the shell.
  const FlowboardApp({super.key});

  @override
  State<FlowboardApp> createState() => _FlowboardAppState();
}

class _FlowboardAppState extends State<FlowboardApp> with SingleTickerProviderStateMixin {
  late final AnimationController _tabMotion =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 420), value: 1);
  late final Animation<double> _tabCurve = CurvedAnimation(parent: _tabMotion, curve: Curves.easeOutCubic);
  late final Animation<double> _tabFade = Tween<double>(begin: 0.35, end: 1).animate(_tabCurve);
  double _tabDirection = 1;
  bool _motion = false;
  late final List<TopLevelDestination> _destinations =
      TopLevelDestination.forRole(getIt<CurrentEmployeeProvider>().currentRole());

  late final List<GlobalKey<NavigatorState>> _navigatorKeys =
      List<GlobalKey<NavigatorState>>.generate(
    _destinations.length,
    (int index) => GlobalKey<NavigatorState>(),
  );

  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    getIt<TabSwitcher>().attach(_selectRoute);
  }

  @override
  void dispose() {
    getIt<TabSwitcher>().detach();
    _tabMotion.dispose();
    super.dispose();
  }

  /// Switches to the tab whose first screen is [route]; ignored when the role has no such tab.
  void _selectRoute(String route) {
    final int index = _destinations.indexWhere((TopLevelDestination destination) => destination.route == route);
    if (index != -1) _onSelect(index);
  }

  void _onSelect(int index) {
    _navigatorKeys[index].currentState?.popUntil((Route<dynamic> route) => route.isFirst);
    if (index != _selectedIndex && _motion) {
      _tabDirection = index > _selectedIndex ? 1 : -1;
      _tabMotion.forward(from: 0);
    }
    setState(() => _selectedIndex = index);
  }

  Future<void> _onBack(bool didPop, Object? result) async {
    if (didPop) return;
    final NavigatorState? navigator = _navigatorKeys[_selectedIndex].currentState;
    if (navigator != null && await navigator.maybePop()) return;
    if (_selectedIndex != 0) {
      setState(() => _selectedIndex = 0);
    } else {
      await SystemNavigator.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    _motion = AppearanceScope.motionOf(context);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: _onBack,
      child: Scaffold(
        extendBody: true,
        backgroundColor: Colors.transparent,
        body: FadeTransition(
          opacity: _tabFade,
          child: AnimatedBuilder(
            animation: _tabCurve,
            builder: (BuildContext context, Widget? child) {
              final double remaining = 1 - _tabCurve.value;
              return Transform.translate(
                offset: Offset(_tabDirection * 28 * remaining, 0),
                child: Transform.scale(scale: 1 - 0.015 * remaining, child: child),
              );
            },
            child: IndexedStack(
              index: _selectedIndex,
              children: <Widget>[
                for (int i = 0; i < _destinations.length; i++)
                  TabNavigator(navigatorKey: _navigatorKeys[i], initialRoute: _destinations[i].route),
              ],
            ),
          ),
        ),
        bottomNavigationBar: FlowboardBottomBar(
          destinations: _destinations,
          selectedIndex: _selectedIndex,
          onSelect: _onSelect,
        ),
      ),
    );
  }
}

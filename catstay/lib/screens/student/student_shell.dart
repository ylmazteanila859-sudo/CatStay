import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/widgets.dart';
import '../../models.dart';
import '../../services/auth_service.dart';
import '../auth/login_screen.dart';
import '../shared/chat_screens.dart';
import '../shared/reservations_screen.dart';
import 'explore_screen.dart';
import 'map_screen.dart';

/// Student interface. [user] == null means the person is a guest.
class StudentShell extends StatefulWidget {
  final AppUser? user;
  const StudentShell({super.key, required this.user});
  @override
  State<StudentShell> createState() => _StudentShellState();
}

class _StudentShellState extends State<StudentShell> {
  int idx = 0;
  final filter = ListingFilter();

  @override
  void initState() {
    super.initState();
    final u = widget.user;
    if (u != null) AuthService.setupPush(u.uid, u.role);
  }

  @override
  void dispose() {
    filter.dispose();
    super.dispose();
  }

  void _login() =>
      Navigator.push(context, MaterialPageRoute(builder: (_) => const LoginScreen()));

  @override
  Widget build(BuildContext context) {
    final u = widget.user;
    final pages = <Widget>[
      ExploreScreen(user: u),
      MapScreen(user: u),
      u == null
          ? LockedView(message: 'Log in to reserve a room.', onLogin: _login)
          : ReservationsScreen(user: u, asOwner: false),
      u == null
          ? LockedView(message: 'Log in to message owners.', onLogin: _login)
          : MessagesScreen(user: u),
    ];
    const dests = [
      (Icons.explore_outlined, Icons.explore, 'Explore'),
      (Icons.map_outlined, Icons.map, 'Map'),
      (Icons.event_available_outlined, Icons.event_available, 'Reservations'),
      (Icons.chat_bubble_outline, Icons.chat_bubble, 'Messages'),
    ];
    final wide = MediaQuery.of(context).size.width >= 900;
    return ChangeNotifierProvider.value(
      value: filter,
      child: Scaffold(
        body: wide
            ? Row(children: [
                NavigationRail(
                  selectedIndex: idx,
                  onDestinationSelected: (i) => setState(() => idx = i),
                  labelType: NavigationRailLabelType.all,
                  destinations: [
                    for (final d in dests)
                      NavigationRailDestination(
                          icon: Icon(d.$1), selectedIcon: Icon(d.$2), label: Text(d.$3))
                  ],
                ),
                Expanded(child: pages[idx]),
              ])
            : pages[idx],
        bottomNavigationBar: wide
            ? null
            : NavigationBar(
                selectedIndex: idx,
                onDestinationSelected: (i) => setState(() => idx = i),
                destinations: [
                  for (final d in dests)
                    NavigationDestination(
                        icon: Icon(d.$1), selectedIcon: Icon(d.$2), label: d.$3)
                ],
              ),
      ),
    );
  }
}

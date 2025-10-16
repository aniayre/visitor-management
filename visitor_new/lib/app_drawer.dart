import 'package:flutter/material.dart';
import 'dashboard_page.dart';
import 'form_page.dart';
import 'client_data_page.dart';
import 'vehicle_page.dart';
import 'vehicle_data_page.dart';
import 'add_helmet_page.dart';
import 'assign_helmet_page.dart';
import 'home_page.dart';


class AppDrawer extends StatefulWidget {
  const AppDrawer({super.key});

  @override
  State<AppDrawer> createState() => _AppDrawerState();
}

class _AppDrawerState extends State<AppDrawer>
    with SingleTickerProviderStateMixin {
  bool _visitorExpanded = false;
  bool _helmetExpanded = false;

  late AnimationController _controller;



  @override
  void initState() {
    super.initState();
    _controller =
        AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const textColor = Colors.white;
    const iconColor = Colors.white;

    return Drawer(
      width: 270,
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF1C1C2A), Color(0xFF4A4A6A)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          children: [
            // Drawer Header
            DrawerHeader(
              child: Align(
                alignment: Alignment.topLeft,
                child: Text(
                  '📋 Menu',
                  style: TextStyle(
                    color: textColor,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                ),
              ),
            ),

            // Menu Items
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  _drawerItem(
                    context,
                    title: 'Home (Dashboard)',
                    icon: Icons.home,
                    page: const DashboardPage(),
                    textColor: textColor,
                    iconColor: iconColor,
                  ),

                  // Visitor Dropdown
                  _buildAnimatedExpansionTile(
                    context,
                    title: 'Visitor',
                    icon: Icons.person,
                    expanded: _visitorExpanded,
                    onChanged: (val) => setState(() => _visitorExpanded = val),
                    children: [
                      _subItem(context, 'Add Visitor', const VisitorFormPage()),
                      _subItem(context, 'Visitor Data', const ClientDataPage()),
                    ],
                  ),

                  _drawerItem(
                    context,
                    title: 'Vehicle',
                    icon: Icons.directions_car,
                    page: const VehiclePage(),
                    textColor: textColor,
                    iconColor: iconColor,
                  ),

                  _drawerItem(
                    context,
                    title: 'Vehicle Data',
                    icon: Icons.receipt_long,
                    page: const VehicleDataPage(),
                    textColor: textColor,
                    iconColor: iconColor,
                  ),

                  // Helmet Dropdown
                  _buildAnimatedExpansionTile(
                    context,
                    title: 'Helmet',
                    icon: Icons.shield,
                    expanded: _helmetExpanded,
                    onChanged: (val) => setState(() => _helmetExpanded = val),
                    children: [
                      _subItem(context, 'Add Helmet', const AddHelmetPage()),
                      _subItem(context, 'Assign Helmet', const AssignHelmetPage()),
                    ],
                  ),

                  const Divider(color: Colors.white54),
                  _drawerItem(
                    context,
                    title: 'Logout',
                    icon: Icons.logout,
                    page: const HomePage(),
                    textColor: textColor,
                    iconColor: iconColor,
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Drawer item
  Widget _drawerItem(
      BuildContext context, {
        required String title,
        required IconData icon,
        required Widget page,
        required Color textColor,
        required Color iconColor,
      }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6.0),
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        leading: Icon(icon, color: iconColor),
        title: Text(title,
            style: TextStyle(color: textColor, fontWeight: FontWeight.w500)),
        hoverColor: Colors.white12,
        onTap: () {
          Navigator.pop(context);
          Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => page));
        },
      ),
    );
  }

  // Submenu item
  Widget _subItem(BuildContext context, String title, Widget page) {
    return ListTile(
      dense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16.0),
      title: Text(title, style: const TextStyle(color: Colors.white70)),
      onTap: () {
        Navigator.pop(context);
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => page));
      },
    );
  }

  // Animated ExpansionTile for dropdowns
  Widget _buildAnimatedExpansionTile(
      BuildContext context, {
        required String title,
        required IconData icon,
        required bool expanded,
        required ValueChanged<bool> onChanged,
        required List<Widget> children,
      }) {
    return Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: expanded ? Colors.white10 : Colors.transparent,
        ),
        child: ExpansionTile(
          leading: Icon(icon, color: Colors.white),
          title: Text(
            title,
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
          ),
          trailing: AnimatedRotation(
            turns: expanded ? 0.5 : 0.0,
            duration: const Duration(milliseconds: 300),
            child: const Icon(Icons.keyboard_arrow_down, color: Colors.white),
          ),
          onExpansionChanged: onChanged,
          childrenPadding: const EdgeInsets.only(left: 40),
          children: children.map((child) {
            return TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: expanded ? 1 : 0),
              duration: const Duration(milliseconds: 400),
              curve: Curves.easeOut,
              builder: (context, value, c) => Opacity(
                opacity: value,
                child: Transform.translate(
                  offset: Offset(0, (1 - value) * 20),
                  child: c,
                ),
              ),
              child: child,
            );
          }).toList(),
        ),
      ),
    );
  }
}

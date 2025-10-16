// widgets/profile_popup.dart
import 'package:flutter/material.dart';
import '../services.dart';

class ProfilePopup extends StatefulWidget {
  final Services services;
  final VoidCallback? onDismiss;

  const ProfilePopup({super.key, required this.services, this.onDismiss});

  static void show(BuildContext context, Services services) {
    final overlay = Overlay.of(context);
    late OverlayEntry overlayEntry;

    overlayEntry = OverlayEntry(
      builder: (ctx) => GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () {
          overlayEntry.remove(); // Close popup when tapping outside
        },
        child: Stack(
          children: [
            Positioned(
              top: kToolbarHeight + 8,
              right: 16,
              width: 320,
              child: Material(
                color: Colors.transparent,
                child: ProfilePopup(
                  services: services,
                  onDismiss: () {
                    overlayEntry.remove();
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );

    overlay.insert(overlayEntry);
  }

  @override
  State<ProfilePopup> createState() => _ProfilePopupState();
}

class _ProfilePopupState extends State<ProfilePopup> {
  bool isLoading = true;
  bool showForm = false;
  bool isChanging = false;
  Map<String, dynamic>? user;

  final _currentCtrl = TextEditingController();
  final _newCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();

  final cardColor = const Color(0xFFE1E1E1); // Light card
  final textColor = Colors.black87; // Dark text
  final headingColor = const Color(0xFF2F2F72); // Dashboard heading
  final buttonColor = const Color(0xFFF28C28); // Dashboard primary
  final logoutButtonColor = Colors.red;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    setState(() => isLoading = true);
    try {
      final data = await widget.services.getProfile();
      if (!mounted) return;
      setState(() {
        user = data;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => isLoading = false);
      _showSnack("Failed to load profile: $e", Colors.red);
    }
  }

  Future<void> _changePassword() async {
    if (_newCtrl.text != _confirmCtrl.text) {
      _showSnack("Passwords do not match", Colors.red);
      return;
    }

    setState(() => isChanging = true);
    try {
      await widget.services.changePassword(
        currentPassword: _currentCtrl.text,
        newPassword: _newCtrl.text,
      );

      _showSnack("Password changed", Colors.green);
      _currentCtrl.clear();
      _newCtrl.clear();
      _confirmCtrl.clear();
      setState(() => showForm = false);
    } catch (e) {
      _showSnack("Failed to change password: $e", Colors.red);
    } finally {
      setState(() => isChanging = false);
    }
  }

  Future<void> _logout() async {
    await widget.services.saveToken(''); // Clear token
    if (!mounted) return;
    widget.onDismiss?.call(); // Remove overlay
    Navigator.pushReplacementNamed(context, '/login');
  }

  void _showSnack(String message, Color color) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      color: cardColor,
      elevation: 8,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: isLoading
            ? const SizedBox(
          height: 100,
          child: Center(child: CircularProgressIndicator(color: Colors.black87)),
        )
            : Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (user != null) ...[
              Text(user!['user_name'] ?? '',
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: textColor)),
              const SizedBox(height: 4),
              Text("Email: ${user!['user_email'] ?? '-'}", style: TextStyle(color: textColor)),
              Text("Phone: ${user!['phone'] ?? '-'}", style: TextStyle(color: textColor)),
              Text("Designation: ${user!['designation'] ?? '-'}", style: TextStyle(color: textColor)),
              const Divider(height: 20),
            ],

            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: buttonColor,
                minimumSize: const Size(double.infinity, 40),
              ),
              onPressed: () => setState(() => showForm = !showForm),
              child: Text(showForm ? 'Cancel' : 'Change Password'),
            ),

            if (showForm) ...[
              const SizedBox(height: 8),
              TextField(
                controller: _currentCtrl,
                obscureText: true,
                decoration: const InputDecoration(
                    labelText: "Current Password",
                    border: OutlineInputBorder()),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _newCtrl,
                obscureText: true,
                decoration: const InputDecoration(
                    labelText: "New Password",
                    border: OutlineInputBorder()),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _confirmCtrl,
                obscureText: true,
                decoration: const InputDecoration(
                    labelText: "Confirm Password",
                    border: OutlineInputBorder()),
              ),
              const SizedBox(height: 8),
              ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: buttonColor,
                    minimumSize: const Size(double.infinity, 40),
                  ),
                  onPressed: isChanging ? null : _changePassword,
                  child: Text(isChanging ? 'Updating...' : 'Change Password')),
            ],

            const SizedBox(height: 8),
            ElevatedButton.icon(
              onPressed: _logout,
              icon: const Icon(Icons.logout, color: Colors.white),
              label: const Text("Logout"),
              style: ElevatedButton.styleFrom(
                  backgroundColor: logoutButtonColor,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 40),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12))),
            ),
          ],
        ),
      ),
    );
  }
}

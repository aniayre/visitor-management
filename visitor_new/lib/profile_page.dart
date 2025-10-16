// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'services.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final Services _services = Services();
  bool isLoading = false;
  bool showForm = false;
  bool isChanging = false;

  Map<String, dynamic>? user;

  final _currentCtrl = TextEditingController();
  final _newCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  // Token interceptor concept: logout on 401
  Future<void> _safeApiCall(Future<void> Function() apiCall) async {
    try {
      await apiCall();
    } catch (e) {
      if (e.toString().contains('401')) {
        await _logout();
      } else {
        _showSnack("Error: $e", Colors.red);
      }
    }
  }

  Future<void> _loadProfile() async {
    setState(() => isLoading = true);
    await _safeApiCall(() async {
      final data = await _services.getProfile();
      setState(() { user = data; });
    });
    setState(() => isLoading = false);
  }

  Future<void> _changePassword() async {
    if (_newCtrl.text != _confirmCtrl.text) {
      _showSnack("Passwords do not match", Colors.red);
      return;
    }

    setState(() => isChanging = true);
    await _safeApiCall(() async {
      await _services.changePassword(
        currentPassword: _currentCtrl.text,
        newPassword: _newCtrl.text,
      );
      _showSnack("Password changed successfully", Colors.green);
      _currentCtrl.clear();
      _newCtrl.clear();
      _confirmCtrl.clear();
      setState(() => showForm = false);
    });
    setState(() => isChanging = false);
  }

  Future<void> _logout() async {
    await _services.saveToken('');
    Navigator.pushReplacementNamed(context, '/login');
  }

  void _showSnack(String message, Color color) {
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
    final backgroundGradient = const LinearGradient(
      colors: [Color(0xFF1C1C2A), Color(0xFF4A4A6A)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );

    final cardColor = const Color(0xFFE1E1E1); // Light card
    final headingColor = const Color(0xFF2F2F72); // Dashboard heading color
    final textColor = Colors.black87; // Dark text for card content
    final buttonColor = const Color(0xFFF28C28); // Dashboard primary button
    final logoutButtonColor = Colors.red;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Profile"),
        centerTitle: true,
        backgroundColor: headingColor,
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(gradient: backgroundGradient),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
        child: isLoading
            ? const Center(child: CircularProgressIndicator(color: Colors.white))
            : SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (user != null)
                Card(
                  color: cardColor,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user!['user_name'] ?? '',
                          style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: textColor),
                        ),
                        const SizedBox(height: 8),
                        Text("Email: ${user!['user_email'] ?? '-'}",
                            style: TextStyle(color: textColor)),
                        Text("Phone: ${user!['phone'] ?? '-'}",
                            style: TextStyle(color: textColor)),
                        Text("Designation: ${user!['designation'] ?? '-'}",
                            style: TextStyle(color: textColor)),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 16),
              Card(
                color: cardColor,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                margin: const EdgeInsets.symmetric(vertical: 8),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        "Change Password",
                        style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: headingColor),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: buttonColor,
                          minimumSize: const Size(double.infinity, 48),
                        ),
                        onPressed: () => setState(() => showForm = !showForm),
                        child: Text(showForm ? 'Cancel' : 'Change Password'),
                      ),
                      if (showForm) ...[
                        const SizedBox(height: 12),
                        TextField(
                          controller: _currentCtrl,
                          obscureText: true,
                          decoration: const InputDecoration(
                            labelText: "Current Password",
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _newCtrl,
                          obscureText: true,
                          decoration: const InputDecoration(
                            labelText: "New Password",
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _confirmCtrl,
                          obscureText: true,
                          decoration: const InputDecoration(
                            labelText: "Confirm Password",
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: buttonColor,
                            minimumSize: const Size(double.infinity, 48),
                          ),
                          onPressed: isChanging ? null : _changePassword,
                          child: Text(isChanging ? 'Updating...' : 'Change Password'),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: _logout,
                icon: const Icon(Icons.logout, color: Colors.white),
                label: const Text("Logout"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: logoutButtonColor,
                  minimumSize: const Size(double.infinity, 48),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

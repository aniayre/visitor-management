import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _emailOrPhoneController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _showPassword = false;
  bool _rememberMe = false;
  bool _isLoading = false;

  void _showToast(String message, {Color color = Colors.green}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      ),
    );
  }

  Future<void> _onLogin() async {
    if (!_formKey.currentState!.validate()) {
      _showToast("Please fill in all fields", color: Colors.orange);
      return;
    }

    setState(() => _isLoading = true);

    final emailOrPhone = _emailOrPhoneController.text.trim();
    final password = _passwordController.text.trim();

    try {
      final url = Uri.parse("http://192.168.0.101:3000/api/auth/login");
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "identifier": emailOrPhone,
          "password": password,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data["token"] != null) {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString("token", data["token"]);
          if (data["user"] != null) {
            await prefs.setString("user", jsonEncode(data["user"]));
            await prefs.setString("userId", data["user"]["id"].toString());
          }
          await prefs.setBool("isLoggedIn", true);

          _showToast("Login successful!");

          if (!mounted) return;
          Navigator.pushReplacementNamed(context, "/dashboard");
        } else {
          _showToast("Invalid response from server", color: Colors.red);
        }
      } else if (response.statusCode == 401) {
        _showToast("Invalid credentials", color: Colors.red);
      } else {
        _showToast("Login failed: ${response.reasonPhrase}", color: Colors.red);
      }
    } catch (e) {
      _showToast("Error: $e", color: Colors.red);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isMobile = size.width < 600;
    final isTablet = size.width >= 600 && size.width < 1024;

    // Theme colors
    const backgroundGradient = LinearGradient(
      colors: [Color(0xFF1C1C2A), Color(0xFF4A4A6A)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );
    const cardColor = Color(0xFF2A2A3F);
    const textColor = Colors.white;
    const buttonColor = Color(0xFFF28C28);
    const linkColor = Color(0xFF0077b5);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        leading: BackButton(color: Colors.white),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: const Text("Login", style: TextStyle(color: Colors.white)),
      ),
      body: Container(
        decoration: const BoxDecoration(gradient: backgroundGradient),
        width: double.infinity,
        height: double.infinity,
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: isMobile ? 24 : isTablet ? 80 : 180,
              vertical: 40,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Card(
                color: cardColor,
                elevation: 8,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                child: Padding(
                  padding: const EdgeInsets.all(28),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const Text(
                          "LOGIN",
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: textColor,
                            letterSpacing: 1.2,
                          ),
                        ),
                        const SizedBox(height: 25),
                        // Email / Phone
                        TextFormField(
                          controller: _emailOrPhoneController,
                          style: const TextStyle(color: textColor),
                          decoration: InputDecoration(
                            labelText: "Email or Phone",
                            labelStyle: const TextStyle(color: textColor),
                            enabledBorder: OutlineInputBorder(
                              borderSide: const BorderSide(color: Colors.white24),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderSide: const BorderSide(color: buttonColor),
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          validator: (v) => v!.isEmpty ? "Enter email or phone" : null,
                        ),
                        const SizedBox(height: 18),
                        // Password
                        TextFormField(
                          controller: _passwordController,
                          obscureText: !_showPassword,
                          style: const TextStyle(color: textColor),
                          decoration: InputDecoration(
                            labelText: "Password",
                            labelStyle: const TextStyle(color: textColor),
                            enabledBorder: OutlineInputBorder(
                              borderSide: const BorderSide(color: Colors.white24),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderSide: const BorderSide(color: buttonColor),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _showPassword ? Icons.visibility_off : Icons.visibility,
                                color: Colors.grey,
                              ),
                              onPressed: () => setState(() => _showPassword = !_showPassword),
                            ),
                          ),
                          validator: (v) => v!.isEmpty ? "Enter password" : null,
                        ),
                        const SizedBox(height: 12),
                        // Remember Me + Forgot Password
                        Row(
                          children: [
                            Checkbox(
                              value: _rememberMe,
                              onChanged: (val) => setState(() => _rememberMe = val ?? false),
                              activeColor: buttonColor,
                            ),
                            const Text("Remember Me", style: TextStyle(color: textColor)),
                            const Spacer(),
                            GestureDetector(
                              onTap: () => Navigator.pushNamed(context, "/forgot-password"),
                              child: const Text(
                                "Forgot Password?",
                                style: TextStyle(color: linkColor, decoration: TextDecoration.underline),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 25),
                        // Login Button
                        SizedBox(
                          width: double.infinity,
                          height: 55,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: buttonColor,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            onPressed: _isLoading ? null : _onLogin,
                            child: _isLoading
                                ? const CircularProgressIndicator(color: Colors.white)
                                : const Text(
                              "Login",
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: textColor,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        // Register link
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text("Don’t have an account? ", style: TextStyle(color: textColor)),
                            GestureDetector(
                              onTap: () => Navigator.pushNamed(context, "/register"),
                              child: const Text(
                                "Register",
                                style: TextStyle(color: linkColor, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'services.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _designationController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _showPassword = false;
  bool _showConfirmPassword = false;
  bool _isLoading = false;

  final Services _services = Services();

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

  Future<void> _onRegister() async {
    if (!_formKey.currentState!.validate()) {
      _showToast("Please fill in all fields correctly.", color: Colors.orange);
      return;
    }

    final password = _passwordController.text.trim();
    final confirmPassword = _confirmPasswordController.text.trim();

    if (password != confirmPassword) {
      _showToast("Passwords do not match", color: Colors.red);
      return;
    }

    final userData = {
      "user_name": _fullNameController.text.trim(),
      "user_email": _emailController.text.trim(),
      "phone": _phoneController.text.trim(),
      "designation": _designationController.text.trim(),
      "password": password,
    };

    setState(() => _isLoading = true);

    try {
      final response = await _services.register(userData);

      if (response['success'] == true) {
        _showToast(response['message'], color: Colors.green);

        _formKey.currentState!.reset();
        _fullNameController.clear();
        _emailController.clear();
        _phoneController.clear();
        _designationController.clear();
        _passwordController.clear();
        _confirmPasswordController.clear();

        // ignore: use_build_context_synchronously
        Navigator.pushReplacementNamed(context, "/login");
      } else {
        _showToast(response['message'], color: Colors.red);
      }
    } catch (e) {
      _showToast("Registration failed: $e", color: Colors.red);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Widget _buildTextField(TextEditingController controller, String label,
      {TextInputType inputType = TextInputType.text}) {
    return TextFormField(
      controller: controller,
      style: const TextStyle(color: Colors.white),
      keyboardType: inputType,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      ),
      validator: (v) => v!.isEmpty ? "$label is required" : null,
    );
  }

  Widget _buildPasswordField(
      TextEditingController controller, String label, bool isVisible, VoidCallback toggle) {
    return TextFormField(
      controller: controller,
      obscureText: !isVisible,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        suffixIcon: IconButton(
          icon: Icon(isVisible ? Icons.visibility_off : Icons.visibility, color: Colors.grey),
          onPressed: toggle,
        ),
      ),
      validator: (v) => v!.isEmpty ? "$label is required" : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    const cardColor = Color(0xFF2A2A3F);
    const textColor = Colors.white;
    const buttonColor = Color(0xFFF28C28);
    const linkColor = Color(0xFF0077b5);

    final size = MediaQuery.of(context).size;
    final width = size.width;

    // Responsive width for the form card
    double cardWidth = width * 0.9; // default for mobile
    if (width > 1200) {
      cardWidth = 500; // desktop
    } else if (width > 800) {
      cardWidth = 450; // tablet
    } else if (width > 500) {
      cardWidth = 400; // large mobile
    }

    return Scaffold(
      appBar: AppBar(
        leading: const BackButton(color: Colors.white),
        backgroundColor: cardColor,
        elevation: 0,
        title: const Text("Register", style: TextStyle(color: Colors.white)),
        centerTitle: true,
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF1C1C2A), Color(0xFF4A4A6A)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: cardWidth),
              child: Card(
                color: cardColor,
                elevation: 8,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text(
                          "Create Account",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: textColor,
                          ),
                        ),
                        const SizedBox(height: 20),
                        _buildTextField(_fullNameController, "Full Name"),
                        const SizedBox(height: 16),
                        _buildTextField(_emailController, "Email",
                            inputType: TextInputType.emailAddress),
                        const SizedBox(height: 16),
                        _buildTextField(_phoneController, "Phone",
                            inputType: TextInputType.phone),
                        const SizedBox(height: 16),
                        _buildTextField(_designationController, "Designation"),
                        const SizedBox(height: 16),
                        _buildPasswordField(_passwordController, "Password", _showPassword, () {
                          setState(() => _showPassword = !_showPassword);
                        }),
                        const SizedBox(height: 16),
                        _buildPasswordField(
                            _confirmPasswordController, "Confirm Password", _showConfirmPassword,
                                () {
                              setState(() => _showConfirmPassword = !_showConfirmPassword);
                            }),
                        const SizedBox(height: 25),
                        SizedBox(
                          height: 55,
                          child: ElevatedButton(
                            onPressed: _isLoading ? null : _onRegister,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: buttonColor,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12)),
                            ),
                            child: _isLoading
                                ? const CircularProgressIndicator(color: Colors.white)
                                : const Text(
                              "Register",
                              style: TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text("Already have an account? ",
                                style: TextStyle(color: textColor)),
                            GestureDetector(
                              onTap: () => Navigator.pushNamed(context, "/login"),
                              child: const Text("Login",
                                  style: TextStyle(
                                      color: linkColor, fontWeight: FontWeight.bold)),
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

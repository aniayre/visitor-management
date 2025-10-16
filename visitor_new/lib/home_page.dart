import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  bool _isHoveringLogin = false;
  bool _isHoveringRegister = false;

  @override
  Widget build(BuildContext context) {
    final backgroundGradient = const LinearGradient(
      colors: [Color(0xFF1C1C2A), Color(0xFF4A4A6A)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );

    const primaryButtonColor = Color(0xFFF28C28);
    const secondaryButtonColor = Color(0xFF0077b5);

    final size = MediaQuery.of(context).size;
    final width = size.width;

    // Responsive Sizing
    double logoSize = 120;
    double buttonHeight = 55;
    double buttonFontSize = 16;

    if (width > 1200) {
      logoSize = 180;
      buttonHeight = 70;
      buttonFontSize = 20;
    } else if (width > 800) {
      logoSize = 150;
      buttonHeight = 65;
      buttonFontSize = 18;
    }

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(gradient: backgroundGradient),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return Column(
                children: [
                  // --- Top: Logo + Welcome ---
                  Column(
                    children: [
                      SizedBox(
                        width: logoSize,
                        height: logoSize,
                        child: Image.asset('assets/logo-top-CqJesXRx.png'),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        "Welcome",
                        style: TextStyle(
                          fontSize: buttonFontSize + 10,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "Manage visitors and clients easily",
                        style: TextStyle(
                          fontSize: buttonFontSize - 2,
                          color: Colors.white70,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),

                  // --- Centered Buttons Section ---
                  Expanded(
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24), // 👈 Add this
                        child: ConstrainedBox(
                          constraints: BoxConstraints(maxWidth: 500),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _buildHoverButton(
                                title: "Login",
                                subtitle: "Access your account",
                                color: primaryButtonColor,
                                icon: Icons.login,
                                isHovering: _isHoveringLogin,
                                onHover: (hovering) => setState(() {
                                  _isHoveringLogin = hovering;
                                }),
                                onTap: () => Navigator.pushNamed(context, '/login'),
                                buttonFontSize: buttonFontSize,
                                buttonHeight: buttonHeight,
                              ),
                              const SizedBox(height: 20),
                              _buildHoverButton(
                                title: "Register",
                                subtitle: "Don't have an account?",
                                color: secondaryButtonColor,
                                icon: Icons.person_add,
                                isHovering: _isHoveringRegister,
                                onHover: (hovering) => setState(() {
                                  _isHoveringRegister = hovering;
                                }),
                                onTap: () => Navigator.pushNamed(context, '/register'),
                                buttonFontSize: buttonFontSize,
                                buttonHeight: buttonHeight,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),


                  // --- Bottom: Social Section ---
                  Padding(
                    padding: const EdgeInsets.only(bottom: 20.0, top: 10),
                    child: Column(
                      children: [
                        Text(
                          "Connect with us",
                          style: TextStyle(
                            fontSize: buttonFontSize - 2,
                            fontWeight: FontWeight.w500,
                            color: Colors.white70,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          alignment: WrapAlignment.center,
                          spacing: 25,
                          runSpacing: 12,
                          children: const [
                            FaIcon(FontAwesomeIcons.facebook,
                                color: Color(0xFF3b5998), size: 28),
                            FaIcon(FontAwesomeIcons.linkedin,
                                color: Color(0xFF0077b5), size: 28),
                            FaIcon(FontAwesomeIcons.envelope,
                                color: Colors.redAccent, size: 28),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildHoverButton({
    required String title,
    required String subtitle,
    required Color color,
    required IconData icon,
    required bool isHovering,
    required Function(bool) onHover,
    required VoidCallback onTap,
    required double buttonFontSize,
    required double buttonHeight,
  }) {
    return MouseRegion(
      onEnter: (_) => onHover(true),
      onExit: (_) => onHover(false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        transform:
        // ignore: deprecated_member_use
        isHovering ? (Matrix4.identity()..scale(1.03)) : Matrix4.identity(),
        decoration: BoxDecoration(
          boxShadow: isHovering
              ? [
            BoxShadow(
              // ignore: deprecated_member_use
              color: color.withOpacity(0.4),
              blurRadius: 12,
              spreadRadius: 1,
              offset: const Offset(0, 6),
            )
          ]
              : [],
        ),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: color,
            minimumSize: Size(double.infinity, buttonHeight),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
            padding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
          onPressed: onTap,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: buttonFontSize,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: buttonFontSize - 3,
                        color: Colors.white70,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              Icon(icon, size: 28, color: Colors.white),
            ],
          ),
        ),
      ),
    );
  }
}

  import 'package:flutter/material.dart';
  import 'dashboard_page.dart';
  import 'form_page.dart';
  import 'client_data_page.dart';
  import 'vehicle_page.dart';
  import 'vehicle_data_page.dart';
  import 'home_page.dart';
  import 'login_page.dart';
  import 'register_page.dart';
  import 'auth_guard.dart';

  void main() {
    runApp(const MyApp());
  }

  class MyApp extends StatelessWidget {
    const MyApp({super.key});

    @override
    Widget build(BuildContext context) {
      return MaterialApp(
        title: 'NavTracker',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.orange),
          useMaterial3: true,
        ),
        initialRoute: '/',
        routes: {
          '/': (context) => const HomePage(),
          '/login': (context) => const LoginPage(),
          '/register': (context) => const RegisterPage(),
          '/dashboard': (context) => const AuthGuard(child: DashboardPage()),
          '/form': (context) => const AuthGuard(child: VisitorFormPage()),
          '/client-data': (context) => const AuthGuard(child: ClientDataPage()),
          '/vehicle': (context) => const AuthGuard(child: VehiclePage()),
          '/vehicle-data': (context) => const AuthGuard(child: VehicleDataPage()),
          '/home': (context) => const LoginPage(), // logout redirect
        },
      );
    }
  }

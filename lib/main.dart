import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/date_symbol_data_local.dart'; // Add this import
import 'package:tripresevations/providers/admin_provider.dart';
import 'package:tripresevations/providers/client_provider.dart';
import 'package:tripresevations/screens/admin/dashboard_screen.dart';
import 'package:tripresevations/screens/client/home_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/role_selection.dart';
import 'providers/auth_provider.dart';

void main() async { // Make main async
  // Ensure Flutter is initialized
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize intl for date formatting - IMPORTANT!
  await initializeDateFormatting('fr_FR'); // Add this line

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => AdminProvider()),
        ChangeNotifierProvider(create: (_) => ClientProvider()),
      ],
      child: MaterialApp(
        title: 'Réservation de Bus',
        theme: ThemeData(
          primarySwatch: Colors.blue,
          useMaterial3: true,
          appBarTheme: const AppBarTheme(
            elevation: 0,
            centerTitle: true,
          ),
        ),
        initialRoute: '/',
        routes: {
          '/': (context) => const AuthWrapper(),
          '/login': (context) => const LoginScreen(),
          '/role_selection': (context) => const RoleSelectionScreen(),
        },
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    if (authProvider.isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (authProvider.isAuthenticated) {
      if (authProvider.isAdmin()) {
        return const AdminDashboardScreen(); // Add const
      } else {
        return const ClientHomeScreen(); // Add const
      }
    }

    return const LoginScreen();
  }
}
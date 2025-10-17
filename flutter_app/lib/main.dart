import 'package:flutter/material.dart';
import 'functionality_page.dart';
import 'landing_page.dart';
import 'package:provider/provider.dart';
import 'package:medlife/providers/auth_provider.dart';
import 'package:medlife/screens/admin_dashboard_screen.dart';
import 'package:medlife/screens/curator_dashboard_screen.dart';
import 'package:medlife/screens/welcome_screen.dart';
void main() {
  runApp(PlantApp());
}

class PlantApp extends StatelessWidget {
  const PlantApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Using ChangeNotifierProvider to manage authentication state globally
    return ChangeNotifierProvider(
      create: (context) => AuthProvider(),
      child: MaterialApp(
        title: 'Secure Auth App',
        theme: ThemeData(
          primarySwatch: Colors.teal,
          visualDensity: VisualDensity.adaptivePlatformDensity,
          inputDecorationTheme: InputDecorationTheme(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.teal,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
          ),
        ),
        home: const AuthWrapper(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}



// AuthWrapper intelligently decides which screen to show based on login state.
class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  @override
  void initState() {
    super.initState();
    // When the app starts, immediately try to log the user in with stored credentials.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<AuthProvider>(context, listen: false).tryAutoLogin();
    });
  }

  @override
  Widget build(BuildContext context) {
    // Consumer widget rebuilds whenever the authentication state changes.
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        if (authProvider.isLoading) {
          // Show a loading screen while checking for a stored token.
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        } else if (authProvider.isAuthenticated) {
          // If authenticated, direct to the correct screen based on the user's role.
          // We are mapping roles to your existing MedFlora screens.
          if (authProvider.userRole == 'admin') {
            // Admins are directed to the 'add plant' screen.
            return const WelcomeScreen(); // Your existing screen
          } else {
            // Curators are directed to the main functionality page.
            return const WelcomeScreen(); // Your existing screen
          }
        } else {
          // If not authenticated, show the main WelcomeScreen to let the user choose their path.
          return const WelcomeScreen();
        }
      },
    );
  }
}
import 'package:flutter/material.dart';
import 'auth_screen.dart';
import 'package:medlife/functionality_page.dart';


class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  void _navigateToAuth(BuildContext context, UserRole role) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (ctx) => AuthScreen(role: role),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF00796B), Color(0xFF004D40)], // Teal gradient
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.eco, size: 100, color: Colors.white),
            const SizedBox(height: 20),
            const Text(
              'Welcome to MedFlora',
              style: TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            const Text(
              'Please select your role to continue',
              style: TextStyle(fontSize: 18, color: Colors.white70),
            ),
            const SizedBox(height: 50),
            _buildRoleButton(
              context,
              'General User',
              Icons.person_outline,
                  () {
                // Navigate general users directly to your app's functionality page
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (ctx) => FunctionalityPage()),
                );
              },
            ),
            const SizedBox(height: 20),
            _buildRoleButton(
              context,
              'Admin Login',
              Icons.admin_panel_settings,
                  () => _navigateToAuth(context, UserRole.admin),
            ),
            const SizedBox(height: 20),
            _buildRoleButton(
              context,
              'Curator Login',
              Icons.edit_note,
                  () => _navigateToAuth(context, UserRole.curator),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRoleButton(
      BuildContext context, String title, IconData icon, VoidCallback onPressed) {
    return SizedBox(
      width: MediaQuery.of(context).size.width * 0.7,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon),
        label: Text(title, style: const TextStyle(fontSize: 16)),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: Colors.teal,
          padding: const EdgeInsets.symmetric(vertical: 15),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
        ),
      ),
    );
  }
}

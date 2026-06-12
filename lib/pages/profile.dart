import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../login/authentication.dart';
import '../main.dart'; // ThemeProvider

class Profile extends StatelessWidget {
  const Profile({super.key});

  // Funktion för att återställa all data för användaren
  Future<void> _resetUserData(BuildContext context, String userId) async {
    final firestore = FirebaseFirestore.instance;

    final collections = ['logs', 'goals'];

    for (final col in collections) {
      final snapshot = await firestore
          .collection('users')
          .doc(userId)
          .collection(col)
          .get();

      for (final doc in snapshot.docs) {
        await doc.reference.delete();
      }
    }

    // Visar en snackbar när återställningen är klar
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('All data has been reset')),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Hämtar ThemeProvider för dark mode
    final themeProvider = context.watch<ThemeProvider>();
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    // Hämtar aktuell användare
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      // Sätter bakgrundsfärg för dark mode
      backgroundColor: colors.surface,

      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Sidtitel
            Text(
              'Profile',
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: colors.primary,
              ),
            ),

            const SizedBox(height: 30),

            // Visar användarens email centrerat
            if (user != null)
              Center(
                child: Text(
                  user.email ?? '',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: colors.onSurface,
                  ),
                ),
              ),

            const SizedBox(height: 40),

            // ===== DARK MODE BUTTON =====
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: Icon(
                  themeProvider.isDarkMode ? Icons.dark_mode : Icons.light_mode,
                ),
                label: Text(
                  themeProvider.isDarkMode ? 'Dark mode: ON' : 'Dark mode: OFF',
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: colors.primary,
                  foregroundColor: colors.onPrimary,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: themeProvider.toggleTheme,
              ),
            ),

            const SizedBox(height: 16),

            // ===== RESET DATA BUTTON =====
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.delete_outline),
                label: const Text('Reset all data'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: colors.primary,
                  foregroundColor: colors.onPrimary,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: user == null
                    ? null
                    : () async {
                        // Bekräftelsedialog för att säkerställa användarens beslut
                        final confirmed = await showDialog<bool>(
                          context: context,
                          builder: (_) => AlertDialog(
                            title: const Text('Reset data'),
                            content: const Text(
                              'This will permanently delete all your savings and goals.',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context, false),
                                child: const Text('Cancel'),
                              ),
                              ElevatedButton(
                                onPressed: () => Navigator.pop(context, true),
                                child: const Text('Reset'),
                              ),
                            ],
                          ),
                        );

                        if (confirmed == true) {
                          await _resetUserData(context, user.uid);
                        }
                      },
              ),
            ),

            const SizedBox(height: 16),

            // ===== LOG OUT BUTTON =====
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.logout),
                label: const Text('Log out'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: colors.primary,
                  foregroundColor: colors.onPrimary,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: () async {
                  await Auth().signOut();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

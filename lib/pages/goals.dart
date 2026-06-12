import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class Goals extends StatelessWidget {
  const Goals({super.key});

  /// Visar en dialog för att lägga till nytt mål
  Future<void> showAddGoalDialog(BuildContext context) async {
    final nameController = TextEditingController(); // Kontrollerar namninput
    final targetController = TextEditingController(); // Kontrollerar målbelopp
    final userId = FirebaseAuth.instance.currentUser!.uid; // Hämtar användar-ID

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Add New Goal'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Goal name'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: targetController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Target amount'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context), // Stänger dialog
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final name = nameController.text.trim();
              final target = double.tryParse(targetController.text.trim());

              if (name.isNotEmpty && target != null) {
                // Lägger till nytt mål i Firestore
                await FirebaseFirestore.instance
                    .collection("users")
                    .doc(userId)
                    .collection("goals")
                    .add({
                  "name": name,
                  "target": target,
                  "saved": 0.0,
                });
                Navigator.pop(context); // Stänger dialog efter sparning
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final userId = FirebaseAuth.instance.currentUser!.uid; // Användar-ID
    final theme = Theme.of(context); // Hämtar aktuell tema
    final colors = theme.colorScheme; // Färgpalett
    final isDark = theme.brightness == Brightness.dark; // Dark mode?

    return Container(
      color: colors.surface, // Bakgrundsfärg för sidan
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Rubrik "Goals"
          Text(
            "Goals",
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: colors.primary,
            ),
          ),
          const SizedBox(height: 20),

          // Lista över alla mål
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection("users")
                  .doc(userId)
                  .collection("goals")
                  .snapshots(), // Lyssnar på ändringar i realtid
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final goals = snapshot.data!.docs;

                return ListView(
                  children: [
                    ...goals.map((goal) {
                      final name = goal["name"];
                      final saved = (goal["saved"] ?? 0).toDouble();
                      final target = (goal["target"] ?? 1).toDouble();
                      final progress = (saved / target).clamp(0.0, 1.0); // Progressbar

                      return Container(
                        margin: const EdgeInsets.only(bottom: 16),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: isDark
                              ? colors.surface
                              : colors.surfaceContainerHighest, // Box-färg för dark/light mode
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: colors.primary.withValues(alpha: 0.5),
                            width: 2,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Målnamn
                            Text(
                              name,
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: colors.onSurface,
                              ),
                            ),
                            const SizedBox(height: 10),
                            // Progressbar för målet
                            LinearProgressIndicator(
                              value: progress,
                              minHeight: 12,
                              backgroundColor: colors.onSurface.withValues(alpha: 0.2),
                              valueColor: AlwaysStoppedAnimation<Color>(colors.primary),
                            ),
                            const SizedBox(height: 6),
                            // Visar sparat / målbelopp
                            Text(
                              "${saved.toStringAsFixed(0)} / ${target.toStringAsFixed(0)} kr",
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: colors.onSurface,
                              ),
                            ),
                          ],
                        ),
                      );
                    }),

                    // Knapp för att lägga till nytt mål, samma design som målsboxarna
                    GestureDetector(
                      onTap: () => showAddGoalDialog(context),
                      child: Container(
                        height: 110,
                        margin: const EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          color: isDark
                              ? colors.surface
                              : colors.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: colors.primary.withValues(alpha: 0.5),
                            width: 2,
                          ),
                        ),
                        child: Center(
                          child: Icon(
                            Icons.add,
                            size: 42,
                            color: colors.primary,
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

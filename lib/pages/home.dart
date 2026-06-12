import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../providers/total_saved_provider.dart';

class HomeScreen extends StatelessWidget {
  final String? userEmail;

  const HomeScreen({super.key, this.userEmail});

  String _getFirstName(String? email) {
    if (email == null || email.isEmpty) return 'User';
    final namePart = email.split('@')[0];
    return namePart.split('.').first;
  }

  Future<void> showAmountDialog({
    required BuildContext context,
    required String type,
  }) async {
    final controller = TextEditingController();
    String? selectedGoal;
    String? errorMessage;

    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final userId = FirebaseAuth.instance.currentUser!.uid;

    await showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (dialogContext, setDialogState) {
          return AlertDialog(
            backgroundColor: colors.surface,
            title: Text(
              type == "add" ? 'Add Amount' : 'Withdraw Amount',
              style: TextStyle(color: colors.onSurface),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Dropdown för att välja goal
                StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection("users")
                      .doc(userId)
                      .collection("goals")
                      .snapshots(),
                  builder: (context, snapshot) {
                    final goals = snapshot.data?.docs ?? [];
                    if (goals.isEmpty) {
                      return const Text('No goals available.');
                    }
                    return DropdownButton<String>(
                      isExpanded: true,
                      value: selectedGoal,
                      hint: const Text('Select goal'),
                      items: goals.map((goal) {
                        final name = goal['name'];
                        return DropdownMenuItem(
                          value: goal.id,
                          child: Text(name),
                        );
                      }).toList(),
                      onChanged: (value) =>
                          setDialogState(() => selectedGoal = value),
                    );
                  },
                ),
                const SizedBox(height: 12),
                // Input för belopp
                TextField(
                  controller: controller,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    hintText: 'Enter amount',
                    errorText: errorMessage,
                  ),
                  onChanged: (_) {
                    if (errorMessage != null) setDialogState(() => errorMessage = null);
                  },
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: Text('Cancel', style: TextStyle(color: colors.primary)),
              ),
              ElevatedButton(
                onPressed: () async {
                  final amount = double.tryParse(controller.text);
                  if (amount == null || amount <= 0) {
                    setDialogState(() {
                      errorMessage = 'Enter a valid amount > 0';
                    });
                    return;
                  }

                  // Använder Provider för att lägga till eller ta ut belopp
                  await context.read<TotalSavedProvider>().addLog(
                        amount: amount,
                        type: type,
                        goalId: selectedGoal, // Nu sparas till vald goal
                      );

                  Navigator.pop(dialogContext);
                },
                child: Text(type == 'add' ? 'Save' : 'Withdraw'),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final totalProvider = context.watch<TotalSavedProvider>();
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: 'Welcome ',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: colors.primary,
                    ),
                  ),
                  TextSpan(
                    text: _getFirstName(userEmail),
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Saved',
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: colors.primary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '${totalProvider.totalSaved.toStringAsFixed(0)} kr',
                    style: theme.textTheme.displaySmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                  const SizedBox(height: 40),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ElevatedButton.icon(
                        onPressed: () =>
                            showAmountDialog(context: context, type: 'add'),
                        icon: const Icon(Icons.add),
                        label: const Text('Add'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: colors.primary,
                          foregroundColor: colors.onPrimary,
                        ),
                      ),
                      const SizedBox(width: 16),
                      ElevatedButton.icon(
                        onPressed: () =>
                            showAmountDialog(context: context, type: 'withdraw'),
                        icon: const Icon(Icons.remove),
                        label: const Text('Withdraw'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: colors.primary,
                          foregroundColor: colors.onPrimary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

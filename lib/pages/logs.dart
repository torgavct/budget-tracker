import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';

class Logs extends StatefulWidget {
  const Logs({super.key});

  @override
  State<Logs> createState() => _LogsState();
}

class _LogsState extends State<Logs> {
  // Hämtar nuvarande inloggad användare
  final user = FirebaseAuth.instance.currentUser;

  // Håller reda på vilka månader som är expanderade
  final Map<String, bool> expanded = {};

  @override
  Widget build(BuildContext context) {
    // Hämtar färger och tema från context
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      // Sätter bakgrund för dark mode
      color: colors.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Sidtitel
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            child: Text(
              "Savings Log",
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: colors.primary,
              ),
            ),
          ),

          // Listan med loggar
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection("users")
                  .doc(user!.uid)
                  .collection("logs")
                  .orderBy("timestamp", descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                // Laddningsindikator om data inte finns än
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final logs = snapshot.data!.docs;

                // Visar text om inga loggar finns
                if (logs.isEmpty) {
                  return Center(
                    child: Text(
                      "No logs yet.",
                      style: theme.textTheme.bodyLarge,
                    ),
                  );
                }

                // Gruppera loggar per månad
                final Map<String, List<QueryDocumentSnapshot>> grouped = {};
                for (var log in logs) {
                  final Timestamp ts = log["timestamp"] ?? Timestamp.now();
                  final String monthKey =
                      DateFormat("MMMM yyyy").format(ts.toDate());
                  grouped.putIfAbsent(monthKey, () => []);
                  grouped[monthKey]!.add(log);
                }

                return ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  children: grouped.entries.map((entry) {
                    final month = entry.key;
                    final logsInMonth = entry.value;

                    // Beräknar totalsumma för månaden
                    double total = 0;
                    for (var log in logsInMonth) {
                      final double amount = log["amount"].toDouble();
                      final String type = log["type"];
                      total += type == "add" ? amount : amount;
                    }

                    // Initierar expanded om inte redan
                    expanded.putIfAbsent(month, () => false);

                    return Column(
                      children: [
                        // Header för månad som går att klicka på
                        GestureDetector(
                          onTap: () => setState(
                            () => expanded[month] = !expanded[month]!,
                          ),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 18,
                            ),
                            margin: const EdgeInsets.only(bottom: 16),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? colors.surface
                                  : colors.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: colors.primary.withValues(alpha: 0.6),
                                width: 1.5,
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                // Månadens namn
                                Text(
                                  month,
                                  style: theme.textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: colors.onSurface,
                                  ),
                                ),
                                // Totalt för månaden
                                Text(
                                  "${total.toStringAsFixed(0)} kr",
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: total == 0
                                        ? colors.onSurface
                                            .withValues(alpha: 0.5)
                                        : colors.primary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        // Expanderade loggar för månaden
                        if (expanded[month]!)
                          ...logsInMonth.map((log) {
                            final double amount = log["amount"].toDouble();
                            final String type = log["type"];
                            final Timestamp ts = log["timestamp"];
                            final String dateText = DateFormat(
                              "d MMM • HH:mm",
                            ).format(ts.toDate());

                            // Färg beroende på insättning eller uttag
                            final Color accentColor =
                                type == "add" ? Colors.green : Colors.red;

                            return Container(
                              margin: const EdgeInsets.only(bottom: 10),
                              child: Card(
                                color: isDark
                                    ? colors.surface
                                    : colors.surfaceContainerHighest,
                                elevation: 1,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: ListTile(
                                  // Ikon för insättning eller uttag
                                  leading: Icon(
                                    type == "add" ? Icons.add : Icons.remove,
                                    color: accentColor,
                                  ),
                                  // Belopp
                                  title: Text(
                                    "${type == "add" ? "+" : " "} ${amount.toStringAsFixed(0)} kr",
                                    style: theme.textTheme.bodyLarge?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: accentColor,
                                    ),
                                  ),
                                  // Datum
                                  subtitle: Text(
                                    dateText,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: colors.onSurface
                                          .withValues(alpha: 0.7),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }),
                      ],
                    );
                  }).toList(),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

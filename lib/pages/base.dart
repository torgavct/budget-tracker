import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import 'home.dart';
import 'goals.dart';
import 'logs.dart';
import 'profile.dart';
import '../login/authentication.dart';
import '../providers/total_saved_provider.dart';

// Huvudsida som hanterar navigation mellan olika sektioner
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // Hämtar nuvarande inloggad användare
  final User? _user = Auth().currentUser;
  
  // Index för vilken sida man är i,Det bröjar på 1 för Home sidan
  int _selectedIndex = 1;

  // Lista med alla sidor som visas i appen
  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    // Initialiserar sidorna med provider för HomeScreen
    _pages = [
      const Goals(),
      // Wrappas i ChangeNotifierProvider för att hantera sparad summa
      ChangeNotifierProvider(
        create: (_) => TotalSavedProvider(
          userId: FirebaseAuth.instance.currentUser!.uid,
        ),
        child: HomeScreen(
          userEmail: _user?.email,
        ),
      ),
      const Logs(),
      const Profile(),
    ];
  }

  // Uppdaterar vald flik när användaren trycker på navigation bar
  void _onItemTapped(int index) {
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 243, 243, 243),
      // Visar sidan som motsvarar valt index
      body: _pages[_selectedIndex],
      // Navigation bar med fyra flikar
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.flag), label: "Goals"),
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(icon: Icon(Icons.book), label: "Logs"),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profile"),
        ],
      ),
    );
  }
}
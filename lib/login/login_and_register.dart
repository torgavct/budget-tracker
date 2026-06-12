import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'authentication.dart';

// Inloggningssida som hanterar både login och registrering
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  // Nyckel för att validera formuläret
  final _formKey = GlobalKey<FormState>();
  bool isLogin = true;

  // Lagrar eventuella felmeddelanden
  String? error = '';
  
  // Controllers för email och lösenord
  final TextEditingController _controllerEmail = TextEditingController();
  final TextEditingController _controllerPassword = TextEditingController();

  // Skickar formuläret och utför login eller registrering
  Future<void> _submit() async {
    // Validera formuläret innan vi fortsätr
    if (!_formKey.currentState!.validate()) return;

    try {
      if (isLogin) {
        // Loggar in användare
        await Auth().signInWithEmailAndPassword(
            email: _controllerEmail.text,
            password: _controllerPassword.text);
      } else {
        // ny användare
        await Auth().createUserWithEmailAndPassword(
            email: _controllerEmail.text,
            password: _controllerPassword.text);
      }
    } on FirebaseAuthException catch (e) {
      // Visar felmeddelande om något går fel
      setState(() {
        error = e.message;
      });
    }
  }

  // app titel
  Widget _title() {
    return const Padding(
      padding: EdgeInsets.only(bottom: 70),
      child: Text(
        'COSTRACK',
        style: TextStyle(
          color: Colors.deepPurple,
          fontSize: 32,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  // Textfält för email med validering
  Widget _emailField() {
    return TextFormField(
      controller: _controllerEmail,
      decoration: const InputDecoration(labelText: 'Email'),
      keyboardType: TextInputType.emailAddress,
      validator: (value) {
        // Kontrollerar att email inte är tomt
        if (value == null || value.isEmpty) return 'Email måste fyllas i';
        // Validerar email-format med regex
        if (!RegExp(r'^[\w-.]+@([\w-]+\.)+[\w]{2,4}$').hasMatch(value)) {
          return 'Ange en giltig email';
        }
        return null;
      },
    );
  }

  // Textfält för lösenord med validering och dold text
  Widget _passwordField() {
    return TextFormField(
      controller: _controllerPassword,
      decoration: const InputDecoration(labelText: 'Password'),
      obscureText: true,
      validator: (value) {
        // Kontrollerar att lösenord inte är tomt
        if (value == null || value.isEmpty) return 'Lösenord måste fyllas i';
        // Kräver minst 6 tecken
        if (value.length < 6) return 'Lösenord måste vara minst 6 tecken';
        // Kräver minst en siffra
        if (!RegExp(r'[0-9]').hasMatch(value)) {
          return 'Lösenord måste innehålla minst en siffra';
        }
        // Kräver minst en stor bokstav
        if (!RegExp(r'[A-Z]').hasMatch(value)) {
          return 'Lösenord måste innehålla minst en stor bokstav';
        }
        return null;
      },
    );
  }

  // Visar felmeddelanden om de finns
  Widget _errorMessage() {
    return Text(
      error ?? '',
      style: const TextStyle(color: Colors.red),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        padding: const EdgeInsets.all(20),
        width: double.infinity,
        height: double.infinity,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _title(),
              _emailField(),
              const SizedBox(height: 10),
              _passwordField(),
              const SizedBox(height: 20),
              _errorMessage(),
              const SizedBox(height: 10),
              // Knapp som växlar text beroende på läge
              ElevatedButton(
                onPressed: _submit,
                child: Text(isLogin ? 'Login' : 'Register'),
              ),
              // Knapp för att växla mellan login och registrering
              TextButton(
                onPressed: () => setState(() => isLogin = !isLogin),
                child: Text(isLogin ? 'Register instead' : 'Login instead'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
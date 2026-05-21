/// PROJECT KHANAY KA SCENE
/// AI Home Food Companion - Flutter Mobile App
/// Homemade food, sorted.

import 'package:flutter/material.dart';
import 'theme.dart';
import 'screens/welcome_screen.dart';
import 'screens/chef_registration_screen.dart';
import 'screens/customer_request_screen.dart';
import 'screens/provider_inbox_screen.dart';

void main() {
  runApp(const KhanayKaSceneApp());
}

class KhanayKaSceneApp extends StatelessWidget {
  const KhanayKaSceneApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Khanay Ka Scene',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      initialRoute: '/',
      routes: {
        '/': (context) => const WelcomeScreen(),
        '/chef-registration': (context) => const ChefRegistrationScreen(),
        '/customer-request': (context) => const CustomerRequestScreen(),
        '/provider-inbox': (context) => const ProviderInboxScreen(),
      },
    );
  }
}

import 'package:flutter/material.dart';

class PracticelyHomeScreen extends StatelessWidget {
  const PracticelyHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Practicely')),
      body: const Center(child: Text('Your practice, in one place.')),
    );
  }
}
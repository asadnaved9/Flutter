import 'package:flutter/material.dart';

class DietPlanDetailPage extends StatelessWidget {
  const DietPlanDetailPage({super.key, required this.planId});
  final String planId;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Diet Plan')),
      body: Center(child: Text('Plan ID: $planId — fetch from Firestore')),
    );
  }
}

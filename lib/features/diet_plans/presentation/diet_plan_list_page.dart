import 'package:flutter/material.dart';

class DietPlanListPage extends StatelessWidget {
  const DietPlanListPage({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Diet Plans')),
      body: const Center(child: Text('Diet plans — query diet_plans collection')),
    );
  }
}

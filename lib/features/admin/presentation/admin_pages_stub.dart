import 'package:flutter/material.dart';

class AdminMembersPage extends StatelessWidget {
  const AdminMembersPage({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(appBar: AppBar(title: const Text('Members')), body: const Center(child: Text('Admin member list — paginated query')));
  }
}

class AdminDietPlansPage extends StatelessWidget {
  const AdminDietPlansPage({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(appBar: AppBar(title: const Text('Diet Plans')), body: const Center(child: Text('Admin diet plan management')));
  }
}

class AdminRevenuePage extends StatelessWidget {
  const AdminRevenuePage({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(appBar: AppBar(title: const Text('Revenue')), body: const Center(child: Text('Revenue analytics')));
  }
}

class AdminLiveAttendancePage extends StatelessWidget {
  const AdminLiveAttendancePage({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(appBar: AppBar(title: const Text('Live Attendance')), body: const Center(child: Text('Live check-ins — collectionGroup stream')));
  }
}

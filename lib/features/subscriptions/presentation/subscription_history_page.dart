import 'package:flutter/material.dart';

class SubscriptionHistoryPage extends StatelessWidget {
  const SubscriptionHistoryPage({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Subscription History')),
      body: const Center(child: Text('Subscription history — stream subscriptions collection')),
    );
  }
}

import 'package:flutter/material.dart';

import '../ui/theme.dart';

class StubPage extends StatelessWidget {
  const StubPage({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        '$label · 整理中',
        style: const TextStyle(fontSize: 15, color: sub),
      ),
    );
  }
}

import 'package:flutter/material.dart';

class Mid_layer extends StatelessWidget {
  const MyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Stateless Page"),
      ),
      body: const Center(
        child: Text("This is a StatelessWidget"),
      ),
    );
  }
}
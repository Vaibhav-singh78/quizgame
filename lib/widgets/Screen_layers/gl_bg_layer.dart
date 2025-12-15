import 'package:flutter/material.dart';

class Bg_Layer extends StatelessWidget {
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
import 'package:flutter/material.dart';

import 'core/router/app_router.dart';

void main() {
  runApp(const PUShareApp());
}

class PUShareApp extends StatelessWidget {
  const PUShareApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'PUShare',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
      ),
      routerConfig: appRouter,
    );
  }
}

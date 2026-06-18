// ignore_for_file: use_build_context_synchronously

import 'package:ecommerce_app/core/route/route_paths.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
    @override
  void initState() {
    super.initState();

    /// ⏳ 3 second delay
    Future.delayed(const Duration(seconds: 3), () {
      context.go(RoutePaths.home); 
      /// ❗ Don't decide login here → let redirect handle it
    });
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }
}

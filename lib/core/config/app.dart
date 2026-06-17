import 'package:ecommerce_app/core/di/injection.dart';
import 'package:ecommerce_app/core/services/token_service.dart';
import 'package:ecommerce_app/features/auth/domain/entities/user_entity.dart';
import 'package:ecommerce_app/features/auth/presentation/cubit/screens/login_screen.dart';
import 'package:ecommerce_app/features/product/presentation/screens/product_screen.dart';
import 'package:flutter/widgets.dart';

/// Simple stateful shell for login → product navigation.
/// Replace home: AppShell() with GoRouter in production.
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  UserEntity? _user;
  final TokenService? tokenService = sl<TokenService>();

  @override
  Widget build(BuildContext context) {
    if (tokenService?.getAccessToken() != null) {
      return const ProductScreen();
    } else {
      if (_user == null) {
        return LoginScreen(
          onLoginSuccess: (user) async {
            setState(() => _user = user);
          },
        );
      }
    }
    if (_user == null) {
      return LoginScreen(
        onLoginSuccess: (user) async {
          setState(() => _user = user);
        },
      );
    }
    return const ProductScreen();
  }
}

import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';

/// Driver authentication endpoints were not part of the supplied API contract.
/// Keep the driver application closed until a real server-verified login flow
/// is connected; never expose a dashboard as an unauthenticated placeholder.
class DriverApp extends StatelessWidget {
  const DriverApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Cairn Driver',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: Scaffold(
        backgroundColor: const Color(0xFFF5F8F7),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  Icon(Icons.lock_outline, size: 48, color: Color(0xFF17695E)),
                  SizedBox(height: 20),
                  Text(
                    'Driver access unavailable',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                  ),
                  SizedBox(height: 10),
                  Text(
                    'Driver sign-in has not been connected yet. Please contact your fleet owner until secure driver authentication is available.',
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

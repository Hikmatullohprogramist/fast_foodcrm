import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../auth/state/auth_controller.dart';
import '../state/session_controller.dart';

class StartSessionPage extends StatelessWidget {
  const StartSessionPage({super.key, required this.userName});

  final String userName;

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionController>();
    final auth = context.watch<AuthController>();

    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Assalomu alaykum, $userName',
                  style: Theme.of(context).textTheme.displaySmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Text(
                  'Savdoni boshlash uchun sessiyani oching.',
                  style: Theme.of(context).textTheme.bodyLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                if (session.errorMessage != null)
                  Text(
                    session.errorMessage!,
                    style: const TextStyle(color: Colors.red),
                  ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: session.isBusy
                      ? null
                      : () async {
                          final user = auth.currentUser;
                          if (user == null) return;
                          await session.startSession(user);
                        },
                  child: Text(
                    session.isBusy ? 'Yuklanmoqda...' : 'Ishni boshlash',
                  ),
                ),
                const SizedBox(height: 24),
                TextButton(
                  onPressed: session.isBusy ? null : auth.logout,
                  child: const Text('Chiqish'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

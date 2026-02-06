import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../auth/state/auth_controller.dart';
import '../../auth/ui/pin_login_page.dart';
import '../state/session_controller.dart';
import 'start_session_page.dart';
import '../../pos/ui/pos_home_page.dart';

class SessionGate extends StatefulWidget {
  const SessionGate({super.key});

  @override
  State<SessionGate> createState() => _SessionGateState();
}

class _SessionGateState extends State<SessionGate> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SessionController>().loadActiveSession();
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthController>();
    final session = context.watch<SessionController>();

    if (!auth.isAuthenticated) {
      return const PinLoginPage();
    }
    if (!session.hasActiveSession) {
      return StartSessionPage(userName: auth.currentUser!.name);
    }
    return const PosHomePage();
  }
}

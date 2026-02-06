import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/auth_controller.dart';

class PinLoginPage extends StatefulWidget {
  const PinLoginPage({super.key});

  @override
  State<PinLoginPage> createState() => _PinLoginPageState();
}

class _PinLoginPageState extends State<PinLoginPage> {
  final List<int> _digits = [];

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthController>();
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'PIN orqali kirish',
                  style: Theme.of(context).textTheme.displaySmall,
                ),
                const SizedBox(height: 16),
                _PinDisplay(count: _digits.length),
                const SizedBox(height: 12),
                if (auth.errorMessage != null)
                  Text(
                    auth.errorMessage!,
                    style: const TextStyle(color: Colors.red),
                  ),
                const SizedBox(height: 20),
                SizedBox(
                  height: size.height * 0.48,
                  child: _PinPad(
                    onDigit: _handleDigit,
                    onBackspace: _handleBackspace,
                    onClear: _handleClear,
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: auth.isBusy ? null : _handleSubmit,
                  child: Text(auth.isBusy ? 'Tekshirilmoqda...' : 'Kirish'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _handleDigit(int value) {
    if (_digits.length >= 4) return;
    setState(() {
      _digits.add(value);
    });
  }

  void _handleBackspace() {
    if (_digits.isEmpty) return;
    setState(() {
      _digits.removeLast();
    });
  }

  void _handleClear() {
    setState(() {
      _digits.clear();
    });
  }

  Future<void> _handleSubmit() async {
    if (_digits.length != 4) return;
    final pin = _digits.join();
    final auth = context.read<AuthController>();
    final success = await auth.login(pin);
    if (!mounted) return;
    if (!success) {
      _handleClear();
    }
  }
}

class _PinDisplay extends StatelessWidget {
  const _PinDisplay({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(4, (index) {
        final filled = index < count;
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 8),
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            color: filled ? Colors.black87 : Colors.transparent,
            border: Border.all(color: Colors.black54, width: 2),
            shape: BoxShape.circle,
          ),
        );
      }),
    );
  }
}

class _PinPad extends StatelessWidget {
  const _PinPad({
    required this.onDigit,
    required this.onBackspace,
    required this.onClear,
  });

  final ValueChanged<int> onDigit;
  final VoidCallback onBackspace;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final labels = [
      '1', '2', '3',
      '4', '5', '6',
      '7', '8', '9',
      'C', '0', '<',
    ];
    return GridView.builder(
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 1.2,
      ),
      itemCount: labels.length,
      itemBuilder: (context, index) {
        final label = labels[index];
        return ElevatedButton(
          onPressed: () {
            if (label == 'C') {
              onClear();
            } else if (label == '<') {
              onBackspace();
            } else {
              onDigit(int.parse(label));
            }
          },
          child: Text(label, style: const TextStyle(fontSize: 22)),
        );
      },
    );
  }
}

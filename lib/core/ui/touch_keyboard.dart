import 'package:flutter/material.dart';

enum TouchKeyboardType { numeric, alpha, alphanumeric }

Future<void> showTouchKeyboard({
  required BuildContext context,
  required TextEditingController controller,
  required TouchKeyboardType type,
  String? title,
}) async {
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) {
      return _TouchKeyboardSheet(
        controller: controller,
        type: type,
        title: title,
      );
    },
  );
}

class _TouchKeyboardSheet extends StatefulWidget {
  const _TouchKeyboardSheet({
    required this.controller,
    required this.type,
    this.title,
  });

  final TextEditingController controller;
  final TouchKeyboardType type;
  final String? title;

  @override
  State<_TouchKeyboardSheet> createState() => _TouchKeyboardSheetState();
}

class _TouchKeyboardSheetState extends State<_TouchKeyboardSheet> {
  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final height = widget.type == TouchKeyboardType.numeric
        ? media.size.height * 0.7
        : widget.type == TouchKeyboardType.alphanumeric
            ? media.size.height * 0.62
            : media.size.height * 0.52;
    return SafeArea(
      top: false,
      child: Container(
        height: height,
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          color: Color(0xFFF7F4EE),
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    widget.title ?? 'Kiritish',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  widget.controller.text,
                  style: const TextStyle(fontSize: 20),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: widget.type == TouchKeyboardType.numeric
                  ? _NumericPad(onKey: _handleKey)
                  : widget.type == TouchKeyboardType.alpha
                      ? _AlphaPad(onKey: _handleKey)
                      : _AlphaNumericPad(onKey: _handleKey),
            ),
          ],
        ),
      ),
    );
  }

  void _handleKey(String key) {
    if (key == 'BACK') {
      final text = widget.controller.text;
      if (text.isNotEmpty) {
        widget.controller.text = text.substring(0, text.length - 1);
      }
      setState(() {});
      return;
    }
    if (key == 'SPACE') {
      widget.controller.text = '${widget.controller.text} ';
      setState(() {});
      return;
    }
    widget.controller.text = '${widget.controller.text}$key';
    setState(() {});
  }
}

class _NumericPad extends StatelessWidget {
  const _NumericPad({required this.onKey});

  final ValueChanged<String> onKey;

  @override
  Widget build(BuildContext context) {
    const keys = [
      '1', '2', '3',
      '4', '5', '6',
      '7', '8', '9',
      '0', 'BACK', 'OK',
    ];
    return GridView.builder(
      padding: EdgeInsets.zero,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        childAspectRatio: 2.0,
      ),
      itemCount: keys.length,
      itemBuilder: (context, index) {
        final key = keys[index];
        if (key == 'BACK') {
          return _KeyButton(
            label: '⌫',
            onTap: () => onKey('BACK'),
          );
        }
        if (key == 'OK') {
          return _KeyButton(
            label: 'OK',
            onTap: () => Navigator.pop(context),
          );
        }
        return _KeyButton(
          label: key,
          onTap: () => onKey(key),
        );
      },
    );
  }
}

class _AlphaPad extends StatelessWidget {
  const _AlphaPad({required this.onKey});

  final ValueChanged<String> onKey;

  @override
  Widget build(BuildContext context) {
    const rows = [
      ['Q', 'W', 'E', 'R', 'T', 'Y', 'U', 'I', 'O', 'P'],
      ['A', 'S', 'D', 'F', 'G', 'H', 'J', 'K', 'L'],
      ['Z', 'X', 'C', 'V', 'B', 'N', 'M'],
    ];
    return Column(
      children: [
        for (final row in rows)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (final key in row)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: _KeyButton(
                        label: key,
                        onTap: () => onKey(key),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        Row(
          children: [
            Expanded(
              flex: 2,
              child: _KeyButton(
                label: 'Space',
                onTap: () => onKey('SPACE'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _KeyButton(
                label: '⌫',
                onTap: () => onKey('BACK'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _AlphaNumericPad extends StatelessWidget {
  const _AlphaNumericPad({required this.onKey});

  final ValueChanged<String> onKey;

  @override
  Widget build(BuildContext context) {
    const rows = [
      ['1', '2', '3', '4', '5', '6', '7', '8', '9', '0'],
      ['Q', 'W', 'E', 'R', 'T', 'Y', 'U', 'I', 'O', 'P'],
      ['A', 'S', 'D', 'F', 'G', 'H', 'J', 'K', 'L'],
      ['Z', 'X', 'C', 'V', 'B', 'N', 'M'],
    ];
    return Column(
      children: [
        for (final row in rows)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (final key in row)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: _KeyButton(
                        label: key,
                        onTap: () => onKey(key),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        Row(
          children: [
            Expanded(
              child: _KeyButton(
                label: '+',
                onTap: () => onKey('+'),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: _KeyButton(
                label: '-',
                onTap: () => onKey('-'),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: _KeyButton(
                label: '/',
                onTap: () => onKey('/'),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: _KeyButton(
                label: ':',
                onTap: () => onKey(':'),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: _KeyButton(
                label: '.',
                onTap: () => onKey('.'),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: _KeyButton(
                label: 'Space',
                onTap: () => onKey('SPACE'),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: _KeyButton(
                label: '⌫',
                onTap: () => onKey('BACK'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _KeyButton extends StatelessWidget {
  const _KeyButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        minimumSize: const Size(0, 48),
        padding: EdgeInsets.zero,
      ),
      child: Text(label, style: const TextStyle(fontSize: 18)),
    );
  }
}

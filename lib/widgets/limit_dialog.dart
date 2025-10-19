import 'package:flutter/material.dart';

class LimitDialog extends StatefulWidget {
  final String appName;
  final int? initialLimit;
  final Future<void> Function() onRemoveLimit;

  const LimitDialog({
    super.key,
    required this.appName,
    required this.initialLimit,
    required this.onRemoveLimit,
  });

  @override
  State<LimitDialog> createState() => _LimitDialogState();
}

class _LimitDialogState extends State<LimitDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: widget.initialLimit?.toString() ?? '',
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Ustaw limit dla ${widget.appName}'),
      content: TextField(
        controller: _controller,
        keyboardType: TextInputType.number,
        autofocus: true,
        decoration: const InputDecoration(
          labelText: 'Limit w minutach',
          hintText: 'np. 60',
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Anuluj'),
        ),
        TextButton(
          onPressed: () async {
            await widget.onRemoveLimit();
            if (context.mounted) {
              Navigator.pop(context, -1);
            }
          },
          child: const Text('Usuń limit'),
        ),
        TextButton(
          onPressed: () {
            final minutes = int.tryParse(_controller.text);
            if (minutes != null && minutes > 0) {
              Navigator.pop(context, minutes);
            }
          },
          child: const Text('Zapisz'),
        ),
      ],
    );
  }
}

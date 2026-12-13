import 'package:material_ui/material_ui.dart';

import '../services/secure_pin_service.dart';

class PinPromptDialog extends StatefulWidget {
  const PinPromptDialog({
    super.key,
    required this.pinService,
    required this.userId,
    required this.title,
  });

  final SecurePinService pinService;
  final String userId;
  final String title;

  static Future<bool> show(
    BuildContext context, {
    required SecurePinService pinService,
    required String userId,
    String title = 'Enter booking PIN',
  }) async {
    final bool? ok = await showDialog<bool>(
      context: context,
      builder: (_) =>
          PinPromptDialog(pinService: pinService, userId: userId, title: title),
    );
    return ok ?? false;
  }

  @override
  State<PinPromptDialog> createState() => _PinPromptDialogState();
}

class _PinPromptDialogState extends State<PinPromptDialog> {
  final TextEditingController _controller = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _check() async {
    final bool ok = await widget.pinService.verifyPin(
      widget.userId,
      _controller.text,
    );
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop(true);
    } else {
      setState(() => _error = 'Wrong PIN');
      _controller.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        key: const Key('pinInput'),
        controller: _controller,
        autofocus: true,
        obscureText: true,
        maxLength: 4,
        keyboardType: TextInputType.number,
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 24, letterSpacing: 12),
        decoration: InputDecoration(errorText: _error, counterText: ''),
        onSubmitted: (_) => _check(),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        TextButton(
          key: const Key('pinConfirmButton'),
          onPressed: _check,
          child: const Text('Confirm'),
        ),
      ],
    );
  }
}

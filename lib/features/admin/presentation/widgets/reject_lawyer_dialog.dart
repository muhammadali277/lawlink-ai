import 'package:flutter/material.dart';

import 'package:lawlink/features/admin/presentation/providers/admin_providers.dart';

/// Asks for a rejection reason. Resolves to the reason, or null if cancelled.
Future<String?> showRejectLawyerDialog(BuildContext context) =>
    showDialog<String>(context: context, builder: (_) => const _RejectDialog());

class _RejectDialog extends StatefulWidget {
  const _RejectDialog();

  @override
  State<_RejectDialog> createState() => _RejectDialogState();
}

class _RejectDialogState extends State<_RejectDialog> {
  final _formKey = GlobalKey<FormState>();
  final _reason = TextEditingController();

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      Navigator.of(context).pop(_reason.text.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Reject Lawyer'),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _reason,
          autofocus: true,
          maxLines: 4,
          maxLength: LawyerReviewNotifier.maxReasonLength,
          validator: LawyerReviewNotifier.validateReason,
          decoration: const InputDecoration(
            hintText: 'Why is this application rejected?',
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Reject')),
      ],
    );
  }
}

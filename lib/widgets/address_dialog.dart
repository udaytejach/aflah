import 'package:flutter/material.dart';

import '../models/order.dart';
import '../theme/app_theme.dart';

/// Adds or edits a saved address. Returns the address, or null if
/// cancelled. [initial] keeps its id, so the caller can tell an edit.
Future<Address?> showAddressDialog(
  BuildContext context, {
  Address? initial,
  String name = '',
  String phone = '',
}) => showDialog<Address>(
  context: context,
  builder: (_) => _AddressDialog(initial: initial, name: name, phone: phone),
);

class _AddressDialog extends StatefulWidget {
  final Address? initial;
  final String name;
  final String phone;
  const _AddressDialog({this.initial, this.name = '', this.phone = ''});

  @override
  State<_AddressDialog> createState() => _AddressDialogState();
}

class _AddressDialogState extends State<_AddressDialog> {
  final _form = GlobalKey<FormState>();
  late final Address? a = widget.initial;
  late final _label = TextEditingController(text: a?.label ?? 'Home');
  late final _name = TextEditingController(text: a?.name ?? widget.name);
  late final _phone = TextEditingController(text: a?.phone ?? widget.phone);
  late final _line1 = TextEditingController(text: a?.line1 ?? '');
  late final _line2 = TextEditingController(text: a?.line2 ?? '');
  late final _area = TextEditingController(text: a?.area ?? '');
  late final _zone = TextEditingController(text: a?.zone ?? '');
  late final _city = TextEditingController(text: a?.city ?? 'Doha');

  @override
  void dispose() {
    for (final c in [_label, _name, _phone, _line1, _line2, _area, _zone]) {
      c.dispose();
    }
    _city.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_form.currentState?.validate() ?? false)) return;
    final label = _label.text.trim();
    Navigator.pop(
      context,
      Address(
        id: a?.id ?? '',
        label: label.isEmpty ? 'Other' : label,
        name: _name.text.trim(),
        phone: _phone.text.trim(),
        line1: _line1.text.trim(),
        line2: _line2.text.trim(),
        area: _area.text.trim(),
        zone: _zone.text.trim(),
        city: _city.text.trim(),
      ),
    );
  }

  Widget _field(
    TextEditingController c,
    String label, {
    bool required = true,
    TextInputType? type,
    String? Function(String)? extra,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: TextFormField(
      controller: c,
      keyboardType: type,
      decoration: InputDecoration(labelText: label),
      validator: (v) {
        final t = (v ?? '').trim();
        if (required && t.isEmpty) return 'Required';
        return extra?.call(t);
      },
    ),
  );

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        a == null ? 'Add address' : 'Edit address',
        style: AppText.serif(24),
      ),
      content: SizedBox(
        width: 440,
        child: Form(
          key: _form,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _field(_label, 'Label (Home, Office…)', required: false),
                _field(_name, 'Full name'),
                _field(
                  _phone,
                  'Mobile number',
                  type: TextInputType.phone,
                  extra: (t) => t.replaceAll(RegExp(r'\D'), '').length < 8
                      ? 'Enter a valid mobile number'
                      : null,
                ),
                _field(_line1, 'Building / Villa no., Street no., Flat'),
                _field(_line2, 'Landmark', required: false),
                _field(_area, 'Area'),
                _field(_zone, 'Zone no.', type: TextInputType.number),
                _field(_city, 'City'),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(onPressed: _save, child: const Text('Save address')),
      ],
    );
  }
}

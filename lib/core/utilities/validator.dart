String? requiredField(String? v) =>
    (v == null || v.trim().isEmpty) ? 'Required' : null;

String? emailValidator(String? v) =>
    RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch((v ?? '').trim())
    ? null
    : 'Enter a valid email';

String? phoneValidator(String? v) =>
    (v ?? '').replaceAll(RegExp(r'\D'), '').length >= 10
    ? null
    : 'Enter a valid number';

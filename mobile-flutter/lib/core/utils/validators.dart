String? validateEmail(String? value) {
  final email = value?.trim() ?? '';
  if (email.isEmpty) return 'Email wajib diisi.';
  final pattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  if (!pattern.hasMatch(email)) return 'Format email belum tepat.';
  return null;
}

String? validatePassword(String? value) {
  if ((value ?? '').isEmpty) return 'Kata sandi wajib diisi.';
  return null;
}

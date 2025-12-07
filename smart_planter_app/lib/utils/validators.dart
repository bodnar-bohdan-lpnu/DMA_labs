String? validateEmail(String value) {
  final trimmed = value.trim();
  if (trimmed.isEmpty) return 'Введіть пошту';
  final emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  if (!emailPattern.hasMatch(trimmed)) return 'Введіть коректну пошту';
  return null;
}

String? validateName(String value) {
  if (value.trim().length < 2) return 'Ім’я закоротке';
  final hasDigits = RegExp(r'\d').hasMatch(value);
  if (hasDigits) return 'Ім’я не має містити цифри';
  return null;
}

String? validatePassword(String value) {
  if (value.length < 6) return 'Мінімум 6 символів';
  final hasLetter = RegExp(r'[A-Za-z]').hasMatch(value);
  final hasDigit = RegExp(r'\d').hasMatch(value);
  if (!hasLetter || !hasDigit) {
    return 'Пароль має містити літери та цифри';
  }
  return null;
}

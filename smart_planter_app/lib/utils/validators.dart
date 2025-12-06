String? validateEmail(String value) {
  if (value.isEmpty) return 'Введіть пошту';
  if (!value.contains('@')) return 'Пошта має містити @';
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
  return null;
}

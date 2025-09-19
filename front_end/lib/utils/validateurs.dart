// lib/utils/validators.dart
class Validators {
  static String? required(String? v) =>
      (v == null || v.trim().isEmpty) ? 'Champ requis' : null;
  static String? email(String? v) {
    if (v == null || v.isEmpty) return 'Champ requis';
    final re = RegExp(r'^[^@]+@[^@]+\.[^@]+');
    return re.hasMatch(v) ? null : 'Email invalide';
  }

  static String? positiveNumber(String? v) {
    if (v == null || v.isEmpty) return 'Champ requis';
    final n = double.tryParse(v.replaceAll(',', '.'));
    if (n == null) return 'Nombre invalide';
    if (n <= 0) return 'Doit être > 0';
    return null;
  }
}

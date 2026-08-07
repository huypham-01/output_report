class NumberFormatter {
  NumberFormatter._();

  static String format(String? value) {
    if (value == null || value.isEmpty) return '0';

    return value.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (_) => ',',
    );
  }
}
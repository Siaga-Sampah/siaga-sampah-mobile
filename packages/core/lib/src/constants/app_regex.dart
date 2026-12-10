/// Regular expressions shared across validation and parsing.
abstract final class AppRegex {
  /// Indonesian national identity number (16 digits).
  static final RegExp nik = RegExp(r'^\d{16}$');

  /// Indonesian mobile phone number (`08...`, `628...`, or `+628...`).
  static final RegExp phone = RegExp(r'^(?:\+62|62|0)8[1-9][0-9]{6,11}$');

  /// Basic e-mail shape used by login and profile forms.
  static final RegExp email = RegExp(r'^[\w.+-]+@[\w-]+(\.[\w-]+)+$');

  /// Canonical UUID text representation (any version nibble).
  static final RegExp uuid = RegExp(
    r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-'
    r'[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
  );

  /// One or more whitespace characters.
  static final RegExp whitespace = RegExp(r'\s+');
}

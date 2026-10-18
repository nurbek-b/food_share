/// Pure input validators shared by forms. Rules come from the Koshuna design
/// system ("Правила проверки полей"); keep them in sync with that board.
///
/// Every validator returns `null` when the value is valid, otherwise a
/// [ValidationError] code the UI maps to a localized message.
enum ValidationError {
  phoneFormat,
  codeLength,
  nameLength,
  required,
  titleLength,
  priceInvalid,
  portionsInvalid,
  tooLong,
}

class Validators {
  Validators._();

  /// Local Kyrgyz number without the +996 prefix: exactly 9 digits and the
  /// first digit is not 0. Any non-digit characters (spaces, dashes, brackets) are ignored.
  static ValidationError? phoneLocal(String input) {
    final digits = input.replaceAll(RegExp(r'\D'), '');
    if (!RegExp(r'^[1-9]\d{8}$').hasMatch(digits)) {
      return ValidationError.phoneFormat;
    }
    return null;
  }

  /// Normalizes a valid local number to E.164 (`+996555123456`).
  static String toE164(String localInput) =>
      '+996${localInput.replaceAll(RegExp(r'\D'), '')}';

  /// Firebase phone-auth SMS codes are always 6 digits.
  static ValidationError? smsCode(String input) {
    return RegExp(r'^\d{6}$').hasMatch(input.trim())
        ? null
        : ValidationError.codeLength;
  }

  static ValidationError? personName(String input) {
    final v = input.trim();
    if (v.length < 2 || v.length > 40) return ValidationError.nameLength;
    if (!RegExp(r'^[\p{L}][\p{L} \-]*$', unicode: true).hasMatch(v)) {
      return ValidationError.nameLength;
    }
    return null;
  }

  static ValidationError? dishTitle(String input) {
    final len = input.trim().length;
    return (len < 3 || len > 60) ? ValidationError.titleLength : null;
  }

  static ValidationError? requiredText(String input, {int maxLength = 500}) {
    final v = input.trim();
    if (v.isEmpty) return ValidationError.required;
    if (v.length > maxLength) return ValidationError.tooLong;
    return null;
  }

  static ValidationError? optionalText(
    String input, {
    required int maxLength,
  }) => input.trim().length > maxLength ? ValidationError.tooLong : null;

  /// Whole number >= 1, digits only. No upper limit (product decision).
  static ValidationError? price(String input) {
    final v = input.trim();
    if (!RegExp(r'^\d+$').hasMatch(v)) return ValidationError.priceInvalid;
    return int.parse(v) >= 1 ? null : ValidationError.priceInvalid;
  }

  static ValidationError? portions(String input) {
    final v = input.trim();
    if (!RegExp(r'^\d+$').hasMatch(v)) return ValidationError.portionsInvalid;
    return int.parse(v) >= 1 ? null : ValidationError.portionsInvalid;
  }
}

/// Reusable form validation helpers for Skillora input forms.
class Validators {
  /// Ensures a field is non-empty and meets [minLength] after trimming.
  static String? minLength(
    String? value, {
    required int minLength,
    required String errorMessage,
  }) {
    if (value == null || value.trim().length < minLength) {
      return errorMessage;
    }
    return null;
  }

  /// Ensures a required text field is not blank.
  static String? requiredField(String? value, {String message = 'This field is required'}) {
    if (value == null || value.trim().isEmpty) {
      return message;
    }
    return null;
  }
}

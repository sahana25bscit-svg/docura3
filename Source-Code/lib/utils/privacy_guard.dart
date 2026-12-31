/// Local, offline-only safety helper that gently warns users if they
/// accidentally type something resembling a sensitive government ID or credential.
///
/// Nothing checked here is ever transmitted, logged, or sent off-device.
abstract final class PrivacyGuard {
  static final RegExp _aadhaarLike = RegExp(r'\b\d{4}[\s-]?\d{4}[\s-]?\d{4}\b');
  static final RegExp _panLike = RegExp(r'\b[A-Za-z]{5}\d{4}[A-Za-z]\b');
  static final RegExp _credentialWords = RegExp(
    r'\b(password|passcode|otp|mpin|pin\s*[:=]|cvv)\b',
    caseSensitive: false,
  );

  /// Returns a friendly warning message if [text] appears to contain sensitive
  /// government ID numbers or credentials, or `null` when it looks safe.
  static String? warningFor(String text) {
    final value = text.trim();
    if (value.isEmpty) return null;

    if (_aadhaarLike.hasMatch(value)) {
      return 'This looks like a 12-digit ID number (e.g., Aadhaar). For your safety, please avoid storing ID numbers in notes.';
    }
    if (_panLike.hasMatch(value)) {
      return 'This looks like a PAN number. For your safety, please avoid storing government ID numbers in notes.';
    }
    if (_credentialWords.hasMatch(value)) {
      return 'Avoid saving passwords, OTPs, PINs, or login credentials in preparation notes.';
    }
    return null;
  }
}

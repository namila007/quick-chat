enum PhoneStatus { empty, tooShort, valid, invalid }

/// A phone number typed or pasted by the user, reduced to digits.
class PhoneNumber {
  const PhoneNumber._(this.digits, this.status);

  static const minDigits = 7;
  static const maxDigits = 15;

  // Anything outside this set is invalid rather than silently dropped.
  static final _allowed = RegExp(r'^[0-9\s\-.()]*$');

  // "+44 (0)20...": whether that 0 is dialled is a guess, and a wrong guess
  // opens a stranger's chat.
  static final _optionalZero = RegExp(r'\(\s*0\s*\)');

  // Invisible text-direction marks that often come along with copied numbers.
  static final _marks = RegExp(
    '[\\u200e\\u200f\\u202a-\\u202e\\u2066-\\u2069]',
  );

  factory PhoneNumber.parse(String input) {
    var s = input.replaceAll(_marks, '').trim();
    if (s.startsWith('+')) {
      s = s.substring(1);
    } else if (s.startsWith('00')) {
      s = s.substring(2);
    }
    if (!_allowed.hasMatch(s) || _optionalZero.hasMatch(s)) {
      return const PhoneNumber._('', PhoneStatus.invalid);
    }
    final digits = s.replaceAll(RegExp(r'\D'), '');
    final status = switch (digits.length) {
      0 => PhoneStatus.empty,
      _ when digits.startsWith('0') || digits.length > maxDigits =>
        PhoneStatus.invalid,
      < minDigits => PhoneStatus.tooShort,
      _ => PhoneStatus.valid,
    };
    return PhoneNumber._(digits, status);
  }

  final String digits;
  final PhoneStatus status;

  bool get isValid => status == PhoneStatus.valid;

  Uri get link => Uri.https('wa.me', '/$digits');
}

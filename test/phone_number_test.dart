import 'package:flutter_test/flutter_test.dart';
import 'package:quick_chat/domain/models/phone_number.dart';

void main() {
  PhoneNumber p(String s) => PhoneNumber.parse(s);

  test('empty-like input is empty', () {
    for (final s in ['', '   ', '+', '00', '+ ', '()']) {
      expect(p(s).status, PhoneStatus.empty, reason: '"$s"');
    }
  });

  test('strips spaces, dashes, dots, brackets, + and 00', () {
    for (final s in [
      '+94 77-123 4567',
      '0094771234567',
      '94771234567',
      '  +94 771234567  ',
      '+94.77.123.4567',
      '+94 (77) 123 4567',
      '+94\u00a077\n1234567',
      '\u202a+94 77 123 4567\u202c',
    ]) {
      expect(p(s).digits, '94771234567', reason: '"$s"');
      expect(p(s).status, PhoneStatus.valid, reason: '"$s"');
    }
  });

  test('length limits', () {
    expect(p('123456').status, PhoneStatus.tooShort);
    expect(p('1234567').status, PhoneStatus.valid);
    expect(p('123456789012345').status, PhoneStatus.valid);
    expect(p('1234567890123456').status, PhoneStatus.invalid);
    expect(p('+9477').status, PhoneStatus.tooShort);
  });

  test('first digit is never 0', () {
    for (final s in ['0', '0771234567', '+0771234567', '+0094771234567']) {
      expect(p(s).status, PhoneStatus.invalid, reason: '"$s"');
    }
  });

  test('forbidden characters are invalid, not dropped', () {
    for (final s in [
      'abc',
      '+94 77x1234567',
      '94+771234567',
      '++94771234567',
      '+44 (0) 7911 123456',
      '+94 (0)77 123 4567',
    ]) {
      expect(p(s).status, PhoneStatus.invalid, reason: '"$s"');
    }
  });

  test('link is wa.me with digits only', () {
    expect(p('+94 77 123 4567').link, Uri.parse('https://wa.me/94771234567'));
  });
}

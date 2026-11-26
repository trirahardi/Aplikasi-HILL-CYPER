import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:hill_cipher_app/core/hill_cipher.dart';

void main() {
  group('HillCipher math & sanitization', () {
    test('sanitizeText strips spaces, digits, symbols and uppercases', () {
      expect(HillCipher.sanitizeText('Hello, World! 123'), 'HELLOWORLD');
      expect(HillCipher.sanitizeText('  a-b_c  '), 'ABC');
    });

    test('applyPadding pads with X only when needed', () {
      final p1 = HillCipher.applyPadding('HELP', 2);
      expect(p1.padded, 'HELP');
      expect(p1.paddingCount, 0);

      final p2 = HillCipher.applyPadding('CAT', 2);
      expect(p2.padded, 'CATX');
      expect(p2.paddingCount, 1);

      final p3 = HillCipher.applyPadding('HELLO', 3);
      expect(p3.padded, 'HELLOX');
      expect(p3.paddingCount, 1);

      final p4 = HillCipher.applyPadding('A', 3);
      expect(p4.padded, 'AXX');
      expect(p4.paddingCount, 2);
    });

    test('classic 2x2 encryption & decryption: HELP <-> HIAT', () {
      const key = [
        [3, 3],
        [2, 5],
      ];
      final enc = HillCipher.encrypt('HELP', key);
      expect(enc.output, 'HIAT');
      expect(enc.blockSteps.length, 2);

      final dec = HillCipher.decrypt('HIAT', key);
      expect(dec.output, 'HELP');
      expect(dec.inverseDetails, isNotNull);
      expect(dec.inverseDetails!.inverseMatrix, [
        [15, 17],
        [20, 9],
      ]);
    });

    test('classic 3x3 encryption & decryption: ACT <-> POH with GYBNQKURP', () {
      final key = HillCipher.textToKeyMatrix('GYBNQKURP', 3);
      expect(key, [
        [6, 24, 1],
        [13, 16, 10],
        [20, 17, 15],
      ]);

      final enc = HillCipher.encrypt('ACT', key);
      expect(enc.output, 'POH');

      final dec = HillCipher.decrypt('POH', key);
      expect(dec.output, 'ACT');
      expect(dec.inverseDetails!.inverseMatrix, [
        [8, 5, 10],
        [21, 8, 21],
        [21, 12, 8],
      ]);
    });

    test('invalid keys are rejected cleanly', () {
      // det = 2*4 - 2*4 = 0
      final singular = HillCipher.validateKey([
        [2, 2],
        [4, 4],
      ]);
      expect(singular.isValid, isFalse);

      // det = 2*3 - 0*1 = 6 (even -> gcd(6,26)=2)
      final evenDet = HillCipher.validateKey([
        [2, 0],
        [1, 3],
      ]);
      expect(evenDet.isValid, isFalse);
      expect(evenDet.gcdWith26, 2);

      // det = 13*1 - 0 = 13 (divisible by 13 -> gcd(13,26)=13)
      final div13 = HillCipher.validateKey([
        [13, 0],
        [0, 1],
      ]);
      expect(div13.isValid, isFalse);
      expect(div13.gcdWith26, 13);
    });

    test('random valid key generation & round-trip for 2x2 and 3x3', () {
      final rng = Random(42);
      for (final size in [2, 3]) {
        for (int i = 0; i < 15; i++) {
          final key = HillCipher.generateValidKey(size, random: rng);
          expect(HillCipher.validateKey(key).isValid, isTrue);

          final enc = HillCipher.encrypt('KRIPTOGRAFI HILL CIPHER', key);
          final dec = HillCipher.decrypt(enc.output, key);
          expect(dec.output, enc.paddedInput);
        }
      }
    });
  });
}

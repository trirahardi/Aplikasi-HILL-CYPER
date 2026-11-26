import 'dart:math';

/// Validation result for a Hill Cipher key matrix (mod 26).
class KeyValidationResult {
  final bool isValid;
  final int rawDeterminant;
  final int detMod26;
  final int gcdWith26;
  final int? detInverse;
  final String message;

  const KeyValidationResult({
    required this.isValid,
    required this.rawDeterminant,
    required this.detMod26,
    required this.gcdWith26,
    required this.detInverse,
    required this.message,
  });
}

/// Detailed intermediate matrices when computing K^-1 mod 26.
class InverseKeyDetails {
  final int rawDeterminant;
  final int detMod26;
  final int detInverse;
  final List<List<int>> cofactorMatrix;
  final List<List<int>> adjugateMatrix;
  final List<List<int>> inverseMatrix;

  const InverseKeyDetails({
    required this.rawDeterminant,
    required this.detMod26,
    required this.detInverse,
    required this.cofactorMatrix,
    required this.adjugateMatrix,
    required this.inverseMatrix,
  });
}

/// Step-by-step calculation details for a single text block.
class BlockStep {
  final int blockIndex;
  final String inputLetters;
  final List<int> inputVector;
  final List<String> rowEquations;
  final List<int> rawProducts;
  final List<int> modProducts;
  final String outputLetters;

  const BlockStep({
    required this.blockIndex,
    required this.inputLetters,
    required this.inputVector,
    required this.rowEquations,
    required this.rawProducts,
    required this.modProducts,
    required this.outputLetters,
  });
}

/// Complete result of a Hill Cipher encryption or decryption operation.
class HillCipherResult {
  final bool isEncrypt;
  final int size;
  final String rawInput;
  final String cleanedInput;
  final String paddedInput;
  final int paddingCount;
  final String output;
  final List<List<int>> keyMatrix;
  final InverseKeyDetails? inverseDetails;
  final List<BlockStep> blockSteps;

  const HillCipherResult({
    required this.isEncrypt,
    required this.size,
    required this.rawInput,
    required this.cleanedInput,
    required this.paddedInput,
    required this.paddingCount,
    required this.output,
    required this.keyMatrix,
    required this.inverseDetails,
    required this.blockSteps,
  });
}

/// Pure Dart implementation of the classic Hill Cipher (mod 26, A-Z, column vectors).
///
/// Convention:
/// - Encryption: C = (K * P) mod 26
/// - Decryption: P = (K^-1 * C) mod 26
/// - Alphabet: A = 0, B = 1, ..., Z = 25
/// - Non-alphabetic characters are stripped; padding uses 'X'.
class HillCipher {
  static const int modulus = 26;
  static const String paddingChar = 'X';
  static final RegExp _nonAlphaRegex = RegExp(r'[^A-Z]');

  /// Ensures a non-negative modulo 26 result in [0, 25].
  static int mod26(int value) => ((value % modulus) + modulus) % modulus;

  /// Converts a single uppercase A-Z character to 0..25.
  static int charToInt(String ch) => ch.codeUnitAt(0) - 65;

  /// Converts 0..25 (or any int, via mod26) to an uppercase A-Z character.
  static String intToChar(int value) => String.fromCharCode(65 + mod26(value));

  /// Uppercases and strips spaces, digits, and symbols (keeps only A-Z).
  static String sanitizeText(String input) {
    return input.toUpperCase().replaceAll(_nonAlphaRegex, '');
  }

  /// Pads cleaned A-Z text with 'X' so its length is a multiple of [size].
  static ({String padded, int paddingCount}) applyPadding(
    String cleaned,
    int size,
  ) {
    if (cleaned.isEmpty) {
      return (padded: '', paddingCount: 0);
    }
    final remainder = cleaned.length % size;
    if (remainder == 0) {
      return (padded: cleaned, paddingCount: 0);
    }
    final padCount = size - remainder;
    return (padded: cleaned + (paddingChar * padCount), paddingCount: padCount);
  }

  /// Converts a keyword of length [size]*[size] into a [size]x[size] matrix (row-major).
  static List<List<int>> textToKeyMatrix(String keyword, int size) {
    final cleaned = sanitizeText(keyword);
    final needed = size * size;
    if (cleaned.length != needed) {
      throw ArgumentError(
        'Kata kunci harus terdiri dari tepat $needed huruf A–Z untuk matriks $size×$size.',
      );
    }
    return List.generate(
      size,
      (r) => List.generate(size, (c) => charToInt(cleaned[r * size + c])),
    );
  }

  /// Converts a key matrix into its corresponding A-Z keyword string.
  static String keyMatrixToText(List<List<int>> matrix) {
    final buffer = StringBuffer();
    for (final row in matrix) {
      for (final val in row) {
        buffer.write(intToChar(val));
      }
    }
    return buffer.toString();
  }

  /// Greatest Common Divisor using Euclidean algorithm.
  static int gcd(int a, int b) {
    var x = a.abs();
    var y = b.abs();
    while (y != 0) {
      final t = x % y;
      x = y;
      y = t;
    }
    return x;
  }

  /// Multiplicative inverse of [a] modulo 26, or null if it does not exist.
  static int? modInverse26(int a) {
    final normalized = mod26(a);
    for (int x = 1; x < modulus; x++) {
      if ((normalized * x) % modulus == 1) {
        return x;
      }
    }
    return null;
  }

  /// Exact integer determinant for a 2x2 or 3x3 matrix.
  static int determinant(List<List<int>> m) {
    final n = m.length;
    if (n == 2) {
      return m[0][0] * m[1][1] - m[0][1] * m[1][0];
    } else if (n == 3) {
      return m[0][0] * (m[1][1] * m[2][2] - m[1][2] * m[2][1]) -
          m[0][1] * (m[1][0] * m[2][2] - m[1][2] * m[2][0]) +
          m[0][2] * (m[1][0] * m[2][1] - m[1][1] * m[2][0]);
    }
    throw ArgumentError('Hanya mendukung matriks 2×2 dan 3×3.');
  }

  /// Validates whether [matrix] is invertible modulo 26.
  static KeyValidationResult validateKey(List<List<int>> matrix) {
    final rawDet = determinant(matrix);
    final detMod = mod26(rawDet);
    final g = gcd(detMod, modulus);
    final inv = modInverse26(detMod);

    if (g == 1 && inv != null) {
      return KeyValidationResult(
        isValid: true,
        rawDeterminant: rawDet,
        detMod26: detMod,
        gcdWith26: g,
        detInverse: inv,
        message: 'Valid • det = $rawDet (≡ $detMod mod 26), gcd = 1',
      );
    }

    String reason;
    if (detMod == 0) {
      reason = 'det ≡ 0 mod 26 (singular)';
    } else if (detMod % 2 == 0 && detMod % 13 == 0) {
      reason = 'det ≡ $detMod mod 26 (habis dibagi 2 & 13)';
    } else if (detMod % 2 == 0) {
      reason = 'det ≡ $detMod mod 26 (bilangan genap)';
    } else {
      reason = 'det ≡ $detMod mod 26 (kelipatan 13)';
    }

    return KeyValidationResult(
      isValid: false,
      rawDeterminant: rawDet,
      detMod26: detMod,
      gcdWith26: g,
      detInverse: null,
      message: 'Tidak valid • $reason, tidak punya invers mod 26',
    );
  }

  /// Computes the cofactor matrix for a 2x2 or 3x3 matrix.
  static List<List<int>> cofactorMatrix(List<List<int>> m) {
    final n = m.length;
    if (n == 2) {
      return [
        [m[1][1], -m[1][0]],
        [-m[0][1], m[0][0]],
      ];
    } else if (n == 3) {
      return List.generate(3, (r) {
        return List.generate(3, (c) {
          final minorRows = [0, 1, 2].where((i) => i != r).toList();
          final minorCols = [0, 1, 2].where((j) => j != c).toList();
          final minor =
              m[minorRows[0]][minorCols[0]] * m[minorRows[1]][minorCols[1]] -
              m[minorRows[0]][minorCols[1]] * m[minorRows[1]][minorCols[0]];
          final sign = ((r + c) % 2 == 0) ? 1 : -1;
          return sign * minor;
        });
      });
    }
    throw ArgumentError('Hanya mendukung matriks 2×2 dan 3×3.');
  }

  /// Transposes a square matrix.
  static List<List<int>> transpose(List<List<int>> m) {
    final n = m.length;
    return List.generate(n, (r) => List.generate(n, (c) => m[c][r]));
  }

  /// Computes the adjugate (transpose of cofactor matrix).
  static List<List<int>> adjugateMatrix(List<List<int>> m) {
    return transpose(cofactorMatrix(m));
  }

  /// Computes K^-1 mod 26 along with intermediate matrices for step-by-step display.
  static InverseKeyDetails computeInverseDetails(List<List<int>> m) {
    final validation = validateKey(m);
    if (!validation.isValid || validation.detInverse == null) {
      throw ArgumentError(validation.message);
    }

    final cof = cofactorMatrix(m);
    final adj = transpose(cof);
    final detInv = validation.detInverse!;
    final n = m.length;

    final invMatrix = List.generate(
      n,
      (r) => List.generate(n, (c) => mod26(detInv * adj[r][c])),
    );

    return InverseKeyDetails(
      rawDeterminant: validation.rawDeterminant,
      detMod26: validation.detMod26,
      detInverse: detInv,
      cofactorMatrix: cof,
      adjugateMatrix: adj,
      inverseMatrix: invMatrix,
    );
  }

  /// Generates a random valid key matrix of size [size]x[size] invertible mod 26.
  static List<List<int>> generateValidKey(int size, {Random? random}) {
    final rng = random ?? Random();
    while (true) {
      final candidate = List.generate(
        size,
        (_) => List.generate(size, (_) => rng.nextInt(modulus)),
      );
      if (validateKey(candidate).isValid) {
        return candidate;
      }
    }
  }

  /// Encrypts [plaintext] using [keyMatrix] (C = K * P mod 26).
  static HillCipherResult encrypt(String plaintext, List<List<int>> keyMatrix) {
    return _process(input: plaintext, keyMatrix: keyMatrix, isEncrypt: true);
  }

  /// Decrypts [ciphertext] using [keyMatrix] (P = K^-1 * C mod 26).
  static HillCipherResult decrypt(
    String ciphertext,
    List<List<int>> keyMatrix,
  ) {
    return _process(input: ciphertext, keyMatrix: keyMatrix, isEncrypt: false);
  }

  static HillCipherResult _process({
    required String input,
    required List<List<int>> keyMatrix,
    required bool isEncrypt,
  }) {
    final size = keyMatrix.length;
    final normalizedKey = List.generate(
      size,
      (r) => List.generate(size, (c) => mod26(keyMatrix[r][c])),
    );

    final validation = validateKey(normalizedKey);
    if (!validation.isValid) {
      throw ArgumentError(validation.message);
    }

    final cleaned = sanitizeText(input);
    if (cleaned.isEmpty) {
      throw ArgumentError('Masukkan minimal 1 huruf A–Z.');
    }

    final (:padded, :paddingCount) = applyPadding(cleaned, size);

    InverseKeyDetails? inverseDetails;
    List<List<int>> activeMatrix;

    if (isEncrypt) {
      activeMatrix = normalizedKey;
    } else {
      inverseDetails = computeInverseDetails(normalizedKey);
      activeMatrix = inverseDetails.inverseMatrix;
    }

    final steps = <BlockStep>[];
    final outputBuffer = StringBuffer();

    final blockCount = padded.length ~/ size;
    for (int b = 0; b < blockCount; b++) {
      final blockLetters = padded.substring(b * size, (b + 1) * size);
      final vec = List.generate(size, (i) => charToInt(blockLetters[i]));

      final rawProducts = <int>[];
      final modProducts = <int>[];
      final equations = <String>[];
      final outLettersBuf = StringBuffer();

      for (int r = 0; r < size; r++) {
        int sum = 0;
        final terms = <String>[];
        for (int c = 0; c < size; c++) {
          final kVal = activeMatrix[r][c];
          final vVal = vec[c];
          sum += kVal * vVal;
          terms.add('($kVal×$vVal)');
        }
        final modded = mod26(sum);
        final outChar = intToChar(modded);

        rawProducts.add(sum);
        modProducts.add(modded);
        outLettersBuf.write(outChar);
        equations.add('${terms.join(' + ')} = $sum ≡ $modded ($outChar)');
      }

      final outLetters = outLettersBuf.toString();
      outputBuffer.write(outLetters);

      steps.add(
        BlockStep(
          blockIndex: b + 1,
          inputLetters: blockLetters,
          inputVector: vec,
          rowEquations: equations,
          rawProducts: rawProducts,
          modProducts: modProducts,
          outputLetters: outLetters,
        ),
      );
    }

    return HillCipherResult(
      isEncrypt: isEncrypt,
      size: size,
      rawInput: input,
      cleanedInput: cleaned,
      paddedInput: padded,
      paddingCount: paddingCount,
      output: outputBuffer.toString(),
      keyMatrix: normalizedKey,
      inverseDetails: inverseDetails,
      blockSteps: steps,
    );
  }
}

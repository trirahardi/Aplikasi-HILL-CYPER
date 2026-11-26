import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/hill_cipher.dart';
import '../theme/cyber_emerald_theme.dart';
import '../widgets/glass_widgets.dart';
import '../widgets/step_by_step_sheet.dart';

enum _CipherMode { encrypt, decrypt }

enum _KeyInputMode { numbers, text }

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const List<List<int>> _defaultKey2x2 = [
    [3, 3],
    [2, 5],
  ];

  static const List<List<int>> _defaultKey3x3 = [
    [6, 24, 1],
    [13, 16, 10],
    [20, 17, 15],
  ];

  _CipherMode _cipherMode = _CipherMode.encrypt;
  _KeyInputMode _keyInputMode = _KeyInputMode.numbers;
  int _matrixSize = 2;

  late List<TextEditingController> _matrixControllers;
  late TextEditingController _keywordController;
  late TextEditingController _textInputController;

  HillCipherResult? _result;
  bool _justCopied = false;

  @override
  void initState() {
    super.initState();
    _matrixControllers = [];
    _keywordController = TextEditingController();
    _textInputController = TextEditingController();
    _loadKeyMatrix(_defaultKey2x2);
  }

  @override
  void dispose() {
    for (final c in _matrixControllers) {
      c.dispose();
    }
    _keywordController.dispose();
    _textInputController.dispose();
    super.dispose();
  }

  void _loadKeyMatrix(List<List<int>> matrix) {
    final size = matrix.length;
    for (final c in _matrixControllers) {
      c.dispose();
    }
    _matrixControllers = [];
    for (int r = 0; r < size; r++) {
      for (int c = 0; c < size; c++) {
        _matrixControllers.add(TextEditingController(text: '${matrix[r][c]}'));
      }
    }
    _keywordController.text = HillCipher.keyMatrixToText(matrix);
  }

  /// Parses the current key matrix from either numeric grid or keyword text.
  /// Returns null if any cell is empty/invalid or keyword length is wrong.
  List<List<int>>? _parseCurrentKeyMatrix() {
    if (_keyInputMode == _KeyInputMode.numbers) {
      final matrix = <List<int>>[];
      for (int r = 0; r < _matrixSize; r++) {
        final row = <int>[];
        for (int c = 0; c < _matrixSize; c++) {
          final raw = _matrixControllers[r * _matrixSize + c].text.trim();
          final parsed = int.tryParse(raw);
          if (parsed == null) return null;
          row.add(parsed);
        }
        matrix.add(row);
      }
      return matrix;
    } else {
      final cleaned = HillCipher.sanitizeText(_keywordController.text);
      if (cleaned.length != _matrixSize * _matrixSize) return null;
      return HillCipher.textToKeyMatrix(cleaned, _matrixSize);
    }
  }

  KeyValidationResult? _currentValidation() {
    final matrix = _parseCurrentKeyMatrix();
    if (matrix == null) return null;
    return HillCipher.validateKey(matrix);
  }

  void _onMatrixSizeChanged(int newSize) {
    if (_matrixSize == newSize) return;
    setState(() {
      _matrixSize = newSize;
      _result = null;
      _loadKeyMatrix(newSize == 2 ? _defaultKey2x2 : _defaultKey3x3);
    });
  }

  void _onKeyInputModeChanged(_KeyInputMode newMode) {
    if (_keyInputMode == newMode) return;
    // Sync current valid matrix to the other representation before switching
    final currentMatrix = _parseCurrentKeyMatrix();
    setState(() {
      _keyInputMode = newMode;
      if (currentMatrix != null) {
        if (newMode == _KeyInputMode.text) {
          _keywordController.text = HillCipher.keyMatrixToText(currentMatrix);
        } else {
          for (int r = 0; r < _matrixSize; r++) {
            for (int c = 0; c < _matrixSize; c++) {
              _matrixControllers[r * _matrixSize + c].text =
                  '${currentMatrix[r][c]}';
            }
          }
        }
      }
    });
  }

  void _onGenerateRandomKey() {
    final key = HillCipher.generateValidKey(_matrixSize);
    setState(() {
      _loadKeyMatrix(key);
      _result = null;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Kunci acak $_matrixSize×$_matrixSize valid berhasil dibuat (${HillCipher.keyMatrixToText(key)})',
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _onProcess() {
    FocusScope.of(context).unfocus();
    final key = _parseCurrentKeyMatrix();
    if (key == null) return;

    try {
      final res = _cipherMode == _CipherMode.encrypt
          ? HillCipher.encrypt(_textInputController.text, key)
          : HillCipher.decrypt(_textInputController.text, key);
      setState(() {
        _result = res;
        _justCopied = false;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Invalid argument(s): ', '')),
        ),
      );
    }
  }

  Future<void> _onCopyResult() async {
    final res = _result;
    if (res == null) return;
    await Clipboard.setData(ClipboardData(text: res.output));
    if (!mounted) return;
    setState(() => _justCopied = true);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Hasil berhasil disalin ke clipboard'),
        duration: Duration(seconds: 2),
      ),
    );
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _justCopied = false);
    });
  }

  void _onSwapToOppositeMode() {
    final res = _result;
    if (res == null) return;
    setState(() {
      _textInputController.text = res.output;
      _cipherMode = _cipherMode == _CipherMode.encrypt
          ? _CipherMode.decrypt
          : _CipherMode.encrypt;
      _result = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final validation = _currentValidation();
    final isKeyValid = validation?.isValid ?? false;

    return Scaffold(
      body: AmbientBackground(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(18, 14, 18, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildHeader(),
                    const SizedBox(height: 16),
                    _buildModeToggle(),
                    const SizedBox(height: 16),
                    _buildKeyCard(validation),
                    const SizedBox(height: 16),
                    _buildInputCard(),
                    const SizedBox(height: 16),
                    ValueListenableBuilder<TextEditingValue>(
                      valueListenable: _textInputController,
                      builder: (context, value, _) {
                        final hasText = HillCipher.sanitizeText(value.text)
                            .isNotEmpty;
                        final canProcess = isKeyValid && hasText;
                        return GradientButton(
                          label: _cipherMode == _CipherMode.encrypt
                              ? 'Enkripsi Teks'
                              : 'Dekripsi Teks',
                          icon: _cipherMode == _CipherMode.encrypt
                              ? Icons.lock_outline_rounded
                              : Icons.lock_open_rounded,
                          onPressed: canProcess ? _onProcess : null,
                        );
                      },
                    ),
                    if (_result != null) ...[
                      const SizedBox(height: 18),
                      _buildResultCard(_result!),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            gradient: CyberEmeraldColors.primaryGradient,
            borderRadius: BorderRadius.circular(13),
            boxShadow: [
              BoxShadow(
                color: CyberEmeraldColors.emerald.withValues(alpha: 0.35),
                blurRadius: 14,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          alignment: Alignment.center,
          child: Text(
            'H',
            style: CyberEmeraldTheme.monoStyle.copyWith(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              color: CyberEmeraldColors.onPrimary,
            ),
          ),
        ),
        const SizedBox(width: 12),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Hill Cipher',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.3,
                  color: CyberEmeraldColors.textPrimary,
                ),
              ),
              Text(
                'Mod 26 • A–Z • Vektor Kolom',
                style: TextStyle(
                  fontSize: 12,
                  color: CyberEmeraldColors.textMuted,
                ),
              ),
            ],
          ),
        ),
        // Matrix Size Toggle Pill (2x2 | 3x3)
        GlassCard(
          padding: const EdgeInsets.all(3),
          borderRadius: 14,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [_buildSizeChip(2, '2×2'), _buildSizeChip(3, '3×3')],
          ),
        ),
      ],
    );
  }

  Widget _buildSizeChip(int size, String label) {
    final active = _matrixSize == size;
    return GestureDetector(
      onTap: () => _onMatrixSizeChanged(size),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
        decoration: BoxDecoration(
          gradient: active ? CyberEmeraldColors.primaryGradient : null,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          label,
          style: CyberEmeraldTheme.monoStyle.copyWith(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: active
                ? CyberEmeraldColors.onPrimary
                : CyberEmeraldColors.textSecondary,
          ),
        ),
      ),
    );
  }

  Widget _buildModeToggle() {
    return GlassCard(
      padding: const EdgeInsets.all(4),
      borderRadius: 16,
      child: Row(
        children: [
          Expanded(
            child: _buildModeTab(
              label: 'Enkripsi',
              icon: Icons.enhanced_encryption_outlined,
              active: _cipherMode == _CipherMode.encrypt,
              onTap: () => setState(() {
                _cipherMode = _CipherMode.encrypt;
                _result = null;
              }),
            ),
          ),
          Expanded(
            child: _buildModeTab(
              label: 'Dekripsi',
              icon: Icons.no_encryption_gmailerrorred_outlined,
              active: _cipherMode == _CipherMode.decrypt,
              onTap: () => setState(() {
                _cipherMode = _CipherMode.decrypt;
                _result = null;
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModeTab({
    required String label,
    required IconData icon,
    required bool active,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 11),
        decoration: BoxDecoration(
          gradient: active ? CyberEmeraldColors.primaryGradient : null,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 16,
              color: active
                  ? CyberEmeraldColors.onPrimary
                  : CyberEmeraldColors.textSecondary,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: active
                    ? CyberEmeraldColors.onPrimary
                    : CyberEmeraldColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildKeyCard(KeyValidationResult? validation) {
    final neededChars = _matrixSize * _matrixSize;
    final cleanedKeyword = HillCipher.sanitizeText(_keywordController.text);

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Row: Title + [Angka | Teks] + Acak button
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Kunci Matriks',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: CyberEmeraldColors.textPrimary,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  color: CyberEmeraldColors.glassInnerCell,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: CyberEmeraldColors.glassBorder),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildSmallToggle(
                      label: 'Angka',
                      active: _keyInputMode == _KeyInputMode.numbers,
                      onTap: () =>
                          _onKeyInputModeChanged(_KeyInputMode.numbers),
                    ),
                    _buildSmallToggle(
                      label: 'Teks',
                      active: _keyInputMode == _KeyInputMode.text,
                      onTap: () => _onKeyInputModeChanged(_KeyInputMode.text),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                onTap: _onGenerateRandomKey,
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: CyberEmeraldColors.validBg,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: CyberEmeraldColors.emerald.withValues(alpha: 0.35),
                    ),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.casino_outlined,
                        size: 15,
                        color: CyberEmeraldColors.emeraldLight,
                      ),
                      SizedBox(width: 4),
                      Text(
                        'Acak',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: CyberEmeraldColors.emeraldLight,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Key Input Body
          if (_keyInputMode == _KeyInputMode.numbers)
            _buildNumericMatrixGrid()
          else
            _buildKeywordInput(cleanedKeyword, neededChars),

          const SizedBox(height: 12),

          // Real-time Validation Status Banner
          _buildValidationBanner(
            validation,
            cleanedKeyword.length,
            neededChars,
          ),
        ],
      ),
    );
  }

  Widget _buildSmallToggle({
    required String label,
    required bool active,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: active
              ? CyberEmeraldColors.emerald.withValues(alpha: 0.25)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            color: active
                ? CyberEmeraldColors.emeraldLight
                : CyberEmeraldColors.textMuted,
          ),
        ),
      ),
    );
  }

  Widget _buildNumericMatrixGrid() {
    return Column(
      children: List.generate(_matrixSize, (r) {
        return Padding(
          padding: EdgeInsets.only(bottom: r == _matrixSize - 1 ? 0 : 10),
          child: Row(
            children: List.generate(_matrixSize, (c) {
              final ctrl = _matrixControllers[r * _matrixSize + c];
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    right: c == _matrixSize - 1 ? 0 : 10,
                  ),
                  child: TextField(
                    controller: ctrl,
                    keyboardType: const TextInputType.numberWithOptions(
                      signed: true,
                    ),
                    textAlign: TextAlign.center,
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'^-?\d*')),
                      LengthLimitingTextInputFormatter(4),
                    ],
                    style: CyberEmeraldTheme.monoStyle.copyWith(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: CyberEmeraldColors.textPrimary,
                    ),
                    onChanged: (_) => setState(() => _result = null),
                    decoration: InputDecoration(
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(vertical: 12),
                      filled: true,
                      fillColor: CyberEmeraldColors.glassInnerCell,
                      hintText: '0',
                      hintStyle: CyberEmeraldTheme.monoStyle.copyWith(
                        color: CyberEmeraldColors.textMuted.withValues(
                          alpha: 0.4,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: CyberEmeraldColors.glassBorder,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: CyberEmeraldColors.emerald,
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        );
      }),
    );
  }

  Widget _buildKeywordInput(String cleanedKeyword, int neededChars) {
    final parsedMatrix = _parseCurrentKeyMatrix();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: _keywordController,
          textCapitalization: TextCapitalization.characters,
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z]')),
            LengthLimitingTextInputFormatter(neededChars),
          ],
          style: CyberEmeraldTheme.monoStyle.copyWith(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            letterSpacing: 3,
            color: CyberEmeraldColors.textPrimary,
          ),
          onChanged: (val) {
            final upper = val.toUpperCase();
            if (val != upper) {
              _keywordController.value = _keywordController.value.copyWith(
                text: upper,
                selection: TextSelection.collapsed(offset: upper.length),
              );
            }
            setState(() => _result = null);
          },
          decoration: InputDecoration(
            hintText: _matrixSize == 2 ? 'Contoh: DDCF' : 'Contoh: GYBNQKURP',
            hintStyle: CyberEmeraldTheme.monoStyle.copyWith(
              fontSize: 14,
              letterSpacing: 1.5,
              color: CyberEmeraldColors.textMuted.withValues(alpha: 0.5),
            ),
            suffixText: '${cleanedKeyword.length}/$neededChars',
            suffixStyle: CyberEmeraldTheme.monoStyle.copyWith(
              fontSize: 12,
              color: cleanedKeyword.length == neededChars
                  ? CyberEmeraldColors.emeraldLight
                  : CyberEmeraldColors.textMuted,
            ),
            filled: true,
            fillColor: CyberEmeraldColors.glassInnerCell,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 13,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: CyberEmeraldColors.glassBorder,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: CyberEmeraldColors.emerald,
                width: 1.5,
              ),
            ),
          ),
        ),
        if (parsedMatrix != null) ...[
          const SizedBox(height: 12),
          Center(
            child: MatrixDisplay(
              title: 'Preview Matriks Kunci (A=0 .. Z=25):',
              matrix: parsedMatrix,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildValidationBanner(
    KeyValidationResult? validation,
    int keywordLen,
    int neededChars,
  ) {
    final bool isValid = validation?.isValid ?? false;
    final String text;
    if (validation == null) {
      text = _keyInputMode == _KeyInputMode.numbers
          ? 'Lengkapi semua sel matriks dengan bilangan bulat.'
          : 'Masukkan tepat $neededChars huruf A–Z ($keywordLen/$neededChars).';
    } else {
      text = validation.message;
    }

    final bgColor = validation == null
        ? CyberEmeraldColors.warningBg
        : (isValid ? CyberEmeraldColors.validBg : CyberEmeraldColors.errorBg);
    final fgColor = validation == null
        ? CyberEmeraldColors.warningText
        : (isValid
              ? CyberEmeraldColors.validText
              : CyberEmeraldColors.errorText);
    final icon = validation == null
        ? Icons.info_outline_rounded
        : (isValid
              ? Icons.check_circle_outline_rounded
              : Icons.error_outline_rounded);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: fgColor.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: fgColor),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: fgColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputCard() {
    final isEncrypt = _cipherMode == _CipherMode.encrypt;

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                isEncrypt ? 'Plaintext (A–Z)' : 'Ciphertext (A–Z)',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: CyberEmeraldColors.textPrimary,
                ),
              ),
              ValueListenableBuilder<TextEditingValue>(
                valueListenable: _textInputController,
                builder: (context, value, _) {
                  if (value.text.isEmpty) return const SizedBox.shrink();
                  return GestureDetector(
                    onTap: () {
                      _textInputController.clear();
                      if (_result != null) {
                        setState(() => _result = null);
                      }
                    },
                    child: const Text(
                      'Hapus',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: CyberEmeraldColors.textMuted,
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _textInputController,
            minLines: 2,
            maxLines: 4,
            textCapitalization: TextCapitalization.characters,
            style: CyberEmeraldTheme.monoStyle.copyWith(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.2,
              color: CyberEmeraldColors.textPrimary,
            ),
            onChanged: (_) {
              if (_result != null) {
                setState(() => _result = null);
              }
            },
            decoration: InputDecoration(
              hintText: isEncrypt
                  ? 'Ketik pesan di sini (misal: HELP)...'
                  : 'Ketik ciphertext di sini (misal: HIAT)...',
              hintStyle: const TextStyle(
                fontSize: 13.5,
                color: CyberEmeraldColors.textMuted,
              ),
              filled: true,
              fillColor: CyberEmeraldColors.glassInnerCell,
              contentPadding: const EdgeInsets.all(14),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(
                  color: CyberEmeraldColors.glassBorder,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(
                  color: CyberEmeraldColors.emerald,
                  width: 1.5,
                ),
              ),
            ),
          ),
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: _textInputController,
            builder: (context, value, _) {
              final cleaned = HillCipher.sanitizeText(value.text);
              if (cleaned.isEmpty) return const SizedBox.shrink();
              final paddingCount = HillCipher.applyPadding(
                cleaned,
                _matrixSize,
              ).paddingCount;
              return Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    _infoChip(
                      'Teks bersih: ${cleaned.length} huruf',
                      CyberEmeraldColors.textSecondary,
                    ),
                    if (paddingCount > 0)
                      _infoChip(
                        'Padding otomatis: +$paddingCount huruf X',
                        CyberEmeraldColors.warningText,
                      ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _infoChip(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: CyberEmeraldColors.glassInnerCell,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: CyberEmeraldColors.glassBorder),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w500,
          color: color,
        ),
      ),
    );
  }

  Widget _buildResultCard(HillCipherResult result) {
    final isEncrypt = result.isEncrypt;

    return GlassCard(
      borderColor: CyberEmeraldColors.emerald.withValues(alpha: 0.45),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  isEncrypt ? 'Hasil Ciphertext' : 'Hasil Plaintext',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: CyberEmeraldColors.emeraldLight,
                  ),
                ),
              ),
              // Quick Swap Button
              InkWell(
                onTap: _onSwapToOppositeMode,
                borderRadius: BorderRadius.circular(9),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: CyberEmeraldColors.glassInnerCell,
                    borderRadius: BorderRadius.circular(9),
                    border: Border.all(color: CyberEmeraldColors.glassBorder),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.swap_vert_rounded,
                        size: 14,
                        color: CyberEmeraldColors.textSecondary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        isEncrypt ? 'Tes Dekripsi' : 'Tes Enkripsi',
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: CyberEmeraldColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // Copy Button
              InkWell(
                onTap: _onCopyResult,
                borderRadius: BorderRadius.circular(9),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: CyberEmeraldColors.validBg,
                    borderRadius: BorderRadius.circular(9),
                    border: Border.all(
                      color: CyberEmeraldColors.emerald.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _justCopied ? Icons.check_rounded : Icons.copy_rounded,
                        size: 14,
                        color: CyberEmeraldColors.emeraldLight,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        _justCopied ? 'Tersalin' : 'Salin',
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: CyberEmeraldColors.emeraldLight,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: CyberEmeraldColors.glassInnerCell,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: CyberEmeraldColors.glassBorder),
            ),
            child: SelectableText(
              result.output,
              style: CyberEmeraldTheme.monoStyle.copyWith(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                letterSpacing: 3,
                color: CyberEmeraldColors.textPrimary,
              ),
            ),
          ),
          const SizedBox(height: 12),
          InkWell(
            onTap: () => showStepByStepSheet(context, result),
            borderRadius: BorderRadius.circular(12),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
              decoration: BoxDecoration(
                color: CyberEmeraldColors.glassFillStrong,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: CyberEmeraldColors.glassBorder),
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons.functions_rounded,
                    size: 17,
                    color: CyberEmeraldColors.emeraldLight,
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Lihat Langkah Perhitungan',
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: CyberEmeraldColors.emeraldLight,
                      ),
                    ),
                  ),
                  SizedBox(width: 8),
                  Icon(
                    Icons.arrow_forward_rounded,
                    size: 16,
                    color: CyberEmeraldColors.emeraldLight,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/hill_cipher.dart';
import '../theme/app_theme.dart';
import '../widgets/cipher_widgets.dart';
import '../widgets/step_by_step_sheet.dart';

enum _CipherMode { encrypt, decrypt }

enum _KeyInputMode { numbers, text }

class HomeScreen extends StatefulWidget {
  final bool isDarkMode;
  final VoidCallback? onToggleTheme;

  const HomeScreen({
    super.key,
    this.isDarkMode = false,
    this.onToggleTheme,
  });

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
          'Kunci acak $_matrixSize×$_matrixSize valid dibuat (${HillCipher.keyMatrixToText(key)})',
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
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 36),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildHeader(),
                  const SizedBox(height: 20),
                  _buildModeToggle(),
                  const SizedBox(height: 16),
                  _buildKeyCard(validation),
                  const SizedBox(height: 14),
                  _buildInputCard(),
                  const SizedBox(height: 16),
                  ValueListenableBuilder<TextEditingValue>(
                    valueListenable: _textInputController,
                    builder: (context, value, _) {
                      final hasText = HillCipher.sanitizeText(
                        value.text,
                      ).isNotEmpty;
                      final canProcess = isKeyValid && hasText;
                      return PrimaryActionButton(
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
                    const SizedBox(height: 16),
                    _buildResultCard(_result!),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    final p = context.palette;

    return Row(
      children: [
        const AppBrandMark(size: 36),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Hill Cipher',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.4,
                  color: p.textPrimary,
                  height: 1.15,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'MOD 26 · A–Z · VEKTOR KOLOM',
                style: AppTheme.mono.copyWith(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0.6,
                  color: p.textMuted,
                ),
              ),
            ],
          ),
        ),
        // Matrix Size Switcher (2×2 | 3×3)
        Container(
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: p.surfaceRecessed,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: p.border),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [_buildSizeChip(2, '2×2'), _buildSizeChip(3, '3×3')],
          ),
        ),
        if (widget.onToggleTheme != null) ...[
          const SizedBox(width: 8),
          Tooltip(
            message: widget.isDarkMode ? 'Mode Terang' : 'Mode Gelap',
            child: InkWell(
              onTap: widget.onToggleTheme,
              borderRadius: BorderRadius.circular(10),
              child: Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: p.surface,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: p.border),
                ),
                child: Icon(
                  widget.isDarkMode
                      ? Icons.light_mode_outlined
                      : Icons.dark_mode_outlined,
                  size: 17,
                  color: p.textSecondary,
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildSizeChip(int size, String label) {
    final p = context.palette;
    final active = _matrixSize == size;
    final isLight = Theme.of(context).brightness == Brightness.light;

    return GestureDetector(
      onTap: () => _onMatrixSizeChanged(size),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: active ? p.surface : Colors.transparent,
          borderRadius: BorderRadius.circular(7),
          boxShadow: active && isLight
              ? const [
                  BoxShadow(
                    color: Color(0x12000000),
                    blurRadius: 3,
                    offset: Offset(0, 1),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: AppTheme.mono.copyWith(
            fontSize: 12,
            fontWeight: active ? FontWeight.w700 : FontWeight.w500,
            color: active ? p.textPrimary : p.textMuted,
          ),
        ),
      ),
    );
  }

  Widget _buildModeToggle() {
    final p = context.palette;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: p.surfaceRecessed,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: p.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildModeTab(
              label: 'Enkripsi',
              icon: Icons.lock_outline_rounded,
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
              icon: Icons.lock_open_rounded,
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
    final p = context.palette;
    final isLight = Theme.of(context).brightness == Brightness.light;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: active ? p.surface : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
          border: active && !isLight
              ? Border.all(color: p.borderStrong, width: 0.8)
              : null,
          boxShadow: active && isLight
              ? const [
                  BoxShadow(
                    color: Color(0x12000000),
                    blurRadius: 4,
                    offset: Offset(0, 1),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 15,
              color: active ? p.textPrimary : p.textMuted,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: active ? FontWeight.w600 : FontWeight.w500,
                color: active ? p.textPrimary : p.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildKeyCard(KeyValidationResult? validation) {
    final p = context.palette;
    final neededChars = _matrixSize * _matrixSize;
    final cleanedKeyword = HillCipher.sanitizeText(_keywordController.text);

    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Kunci Matriks',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: p.textPrimary,
                  ),
                ),
              ),
              // Angka | Teks switcher
              Container(
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  color: p.surfaceRecessed,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: p.border),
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
              // Subtle Outlined Acak Button
              InkWell(
                onTap: _onGenerateRandomKey,
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: p.surface,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: p.borderStrong),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.shuffle_rounded,
                        size: 14,
                        color: p.textSecondary,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        'Acak',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: p.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          if (_keyInputMode == _KeyInputMode.numbers)
            _buildNumericMatrixGrid()
          else
            _buildKeywordInput(cleanedKeyword, neededChars),

          const SizedBox(height: 14),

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
    final p = context.palette;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
        decoration: BoxDecoration(
          color: active ? p.surface : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: active ? FontWeight.w600 : FontWeight.w500,
            color: active ? p.textPrimary : p.textMuted,
          ),
        ),
      ),
    );
  }

  Widget _buildNumericMatrixGrid() {
    final p = context.palette;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Padding(
          padding: const EdgeInsets.only(right: 12),
          child: Text(
            'K =',
            style: AppTheme.mono.copyWith(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: p.textMuted,
            ),
          ),
        ),
        Expanded(
          child: MatrixBrackets(
            bracketColor: p.borderStrong,
            bracketWidth: 8,
            strokeWidth: 1.6,
            spacing: 10,
            child: Column(
              children: List.generate(_matrixSize, (r) {
                return Padding(
                  padding: EdgeInsets.only(
                    bottom: r == _matrixSize - 1 ? 0 : 8,
                  ),
                  child: Row(
                    children: List.generate(_matrixSize, (c) {
                      final ctrl = _matrixControllers[r * _matrixSize + c];
                      return Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(
                            right: c == _matrixSize - 1 ? 0 : 8,
                          ),
                          child: TextField(
                            controller: ctrl,
                            keyboardType: const TextInputType.numberWithOptions(
                              signed: true,
                            ),
                            textAlign: TextAlign.center,
                            inputFormatters: [
                              FilteringTextInputFormatter.allow(
                                RegExp(r'^-?\d*'),
                              ),
                              LengthLimitingTextInputFormatter(4),
                            ],
                            style: AppTheme.mono.copyWith(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: p.textPrimary,
                            ),
                            onChanged: (_) => setState(() => _result = null),
                            decoration: InputDecoration(
                              isDense: true,
                              contentPadding: const EdgeInsets.symmetric(
                                vertical: 11,
                              ),
                              filled: true,
                              fillColor: p.surfaceRecessed,
                              hintText: '0',
                              hintStyle: AppTheme.mono.copyWith(
                                color: p.textMuted.withValues(alpha: 0.45),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: BorderSide(color: p.border),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: BorderSide(
                                  color: p.accent,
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
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildKeywordInput(String cleanedKeyword, int neededChars) {
    final p = context.palette;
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
          style: AppTheme.mono.copyWith(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            letterSpacing: 3,
            color: p.textPrimary,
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
            hintStyle: AppTheme.mono.copyWith(
              fontSize: 13.5,
              letterSpacing: 1.2,
              color: p.textMuted.withValues(alpha: 0.6),
            ),
            suffixText: '${cleanedKeyword.length}/$neededChars',
            suffixStyle: AppTheme.mono.copyWith(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: cleanedKeyword.length == neededChars
                  ? p.validFg
                  : p.textMuted,
            ),
            filled: true,
            fillColor: p.surfaceRecessed,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 12,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: p.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: p.accent, width: 1.5),
            ),
          ),
        ),
        if (parsedMatrix != null) ...[
          const SizedBox(height: 14),
          Center(
            child: MatrixDisplay(
              title: 'Matriks hasil konversi (A=0 .. Z=25)',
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
    final p = context.palette;
    final bool isValid = validation?.isValid ?? false;

    final String text;
    if (validation == null) {
      text = _keyInputMode == _KeyInputMode.numbers
          ? 'Lengkapi semua sel matriks dengan bilangan bulat.'
          : 'Masukkan tepat $neededChars huruf A–Z ($keywordLen/$neededChars).';
    } else {
      text = validation.message;
    }

    final Color bgColor;
    final Color fgColor;
    final Color borderColor;
    final IconData icon;

    if (validation == null) {
      bgColor = p.warningBg;
      fgColor = p.warningFg;
      borderColor = p.warningBorder;
      icon = Icons.info_outline_rounded;
    } else if (isValid) {
      bgColor = p.validBg;
      fgColor = p.validFg;
      borderColor = p.validBorder;
      icon = Icons.check_circle_outline_rounded;
    } else {
      bgColor = p.errorBg;
      fgColor = p.errorFg;
      borderColor = p.errorBorder;
      icon = Icons.error_outline_rounded;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        children: [
          Icon(icon, size: 15, color: fgColor),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: fgColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputCard() {
    final p = context.palette;
    final isEncrypt = _cipherMode == _CipherMode.encrypt;

    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                isEncrypt ? 'Plaintext' : 'Ciphertext',
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: p.textPrimary,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: p.surfaceRecessed,
                  borderRadius: BorderRadius.circular(5),
                  border: Border.all(color: p.border),
                ),
                child: Text(
                  'A–Z',
                  style: AppTheme.mono.copyWith(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    color: p.textMuted,
                  ),
                ),
              ),
              const Spacer(),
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
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 2,
                      ),
                      child: Text(
                        'Hapus',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: p.textMuted,
                        ),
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
            style: AppTheme.mono.copyWith(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.2,
              color: p.textPrimary,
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
              hintStyle: TextStyle(
                fontSize: 13.5,
                color: p.textMuted,
                fontFamily: null,
                letterSpacing: 0,
              ),
              filled: true,
              fillColor: p.surfaceRecessed,
              contentPadding: const EdgeInsets.all(14),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: p.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: p.accent, width: 1.5),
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
                child: Row(
                  children: [
                    Text(
                      '${cleaned.length} huruf bersih',
                      style: AppTheme.mono.copyWith(
                        fontSize: 11.5,
                        color: p.textMuted,
                      ),
                    ),
                    if (paddingCount > 0) ...[
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: Text(
                          '·',
                          style: TextStyle(color: p.textMuted),
                        ),
                      ),
                      Text(
                        'Padding +$paddingCount X',
                        style: AppTheme.mono.copyWith(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: p.warningFg,
                        ),
                      ),
                    ],
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildResultCard(HillCipherResult result) {
    final p = context.palette;
    final isEncrypt = result.isEncrypt;

    return SurfaceCard(
      padding: EdgeInsets.zero,
      borderColor: p.borderStrong,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 14, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        isEncrypt ? 'Hasil Ciphertext' : 'Hasil Plaintext',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: p.textSecondary,
                        ),
                      ),
                    ),
                    // Quick Swap Button
                    _subtleActionPill(
                      icon: Icons.swap_vert_rounded,
                      label: isEncrypt ? 'Tes Dekripsi' : 'Tes Enkripsi',
                      onTap: _onSwapToOppositeMode,
                    ),
                    const SizedBox(width: 6),
                    // Copy Button
                    _subtleActionPill(
                      icon: _justCopied
                          ? Icons.check_rounded
                          : Icons.copy_rounded,
                      label: _justCopied ? 'Tersalin' : 'Salin',
                      highlighted: _justCopied,
                      onTap: _onCopyResult,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: p.surfaceRecessed,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: p.border),
                  ),
                  child: SelectableText(
                    result.output,
                    style: AppTheme.mono.copyWith(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 3.2,
                      color: p.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Divider(height: 1, color: p.border),
          InkWell(
            onTap: () => showStepByStepSheet(context, result),
            borderRadius: const BorderRadius.vertical(
              bottom: Radius.circular(13),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
              child: Row(
                children: [
                  Icon(
                    Icons.functions_rounded,
                    size: 17,
                    color: p.accent,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Lihat Langkah Perhitungan',
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: p.accent,
                      ),
                    ),
                  ),
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 18,
                    color: p.accent,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _subtleActionPill({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    bool highlighted = false,
  }) {
    final p = context.palette;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
        decoration: BoxDecoration(
          color: highlighted ? p.validBg : p.surfaceRecessed,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: highlighted ? p.validBorder : p.border,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 13.5,
              color: highlighted ? p.validFg : p.textSecondary,
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: highlighted ? p.validFg : p.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/hill_cipher.dart';
import '../theme/app_theme.dart';
import 'cipher_widgets.dart';

/// Shows the step-by-step Hill Cipher calculation inside a clean modal bottom sheet.
Future<void> showStepByStepSheet(
  BuildContext context,
  HillCipherResult result,
) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => _StepByStepSheet(result: result),
  );
}

class _StepByStepSheet extends StatelessWidget {
  final HillCipherResult result;

  const _StepByStepSheet({required this.result});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final isEncrypt = result.isEncrypt;
    final inv = result.inverseDetails;

    return DraggableScrollableSheet(
      initialChildSize: 0.84,
      minChildSize: 0.45,
      maxChildSize: 0.94,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: p.canvas,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            border: Border.all(color: p.border),
          ),
          child: Column(
            children: [
              const SizedBox(height: 10),
              // Drag handle
              Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: p.borderStrong,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
              // Header
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 12, 12),
                child: Row(
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: p.accentSubtle,
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: Icon(
                        Icons.functions_rounded,
                        size: 19,
                        color: p.accent,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Langkah ${isEncrypt ? 'Enkripsi' : 'Dekripsi'}',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.2,
                              color: p.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 1),
                          Text(
                            'Hill Cipher ${result.size}×${result.size} · Mod 26 · Vektor Kolom',
                            style: AppTheme.mono.copyWith(
                              fontSize: 11,
                              color: p.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: Icon(
                        Icons.close_rounded,
                        size: 20,
                        color: p.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Divider(height: 1, color: p.border),
              // Scrollable Steps Body
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
                  children: [
                    _buildSectionCard(
                      context,
                      stepNumber: '01',
                      title: 'Pra-pemrosesan Teks',
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _kvRow(context, 'Input asli', result.rawInput),
                          const SizedBox(height: 6),
                          _kvRow(context, 'Hanya A–Z', result.cleanedInput),
                          const SizedBox(height: 6),
                          _kvRow(
                            context,
                            'Setelah padding',
                            result.paddingCount > 0
                                ? '${result.paddedInput} (+${result.paddingCount} huruf X)'
                                : '${result.paddedInput} (tanpa padding)',
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Konversi huruf → angka (A=0 .. Z=25):',
                            style: TextStyle(
                              fontSize: 12,
                              color: p.textMuted,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: List.generate(result.paddedInput.length, (
                              i,
                            ) {
                              final ch = result.paddedInput[i];
                              final num = HillCipher.charToInt(ch);
                              return Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: p.surfaceRecessed,
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(color: p.border),
                                ),
                                child: Text(
                                  '$ch=$num',
                                  style: AppTheme.mono.copyWith(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: p.textPrimary,
                                  ),
                                ),
                              );
                            }),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    if (isEncrypt)
                      _buildSectionCard(
                        context,
                        stepNumber: '02',
                        title: 'Matriks Kunci (K)',
                        child: MatrixDisplay(matrix: result.keyMatrix),
                      )
                    else if (inv != null)
                      _buildSectionCard(
                        context,
                        stepNumber: '02',
                        title: 'Pencarian Matriks Invers (K⁻¹ mod 26)',
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            MatrixDisplay(
                              title: 'Matriks Kunci K',
                              matrix: result.keyMatrix,
                            ),
                            const SizedBox(height: 12),
                            _monoLine(
                              context,
                              'det(K) = ${inv.rawDeterminant} ≡ ${inv.detMod26} (mod 26)',
                            ),
                            const SizedBox(height: 4),
                            _monoLine(
                              context,
                              'det(K)⁻¹ mod 26 = ${inv.detInverse}  (${inv.detMod26} × ${inv.detInverse} = ${inv.detMod26 * inv.detInverse} ≡ 1 mod 26)',
                            ),
                            const SizedBox(height: 14),
                            Wrap(
                              spacing: 14,
                              runSpacing: 12,
                              children: [
                                MatrixDisplay(
                                  title: 'Adjoin adj(K)',
                                  matrix: inv.adjugateMatrix,
                                  accentColor: p.borderStrong,
                                ),
                                MatrixDisplay(
                                  title:
                                      'K⁻¹ = ${inv.detInverse} · adj(K) mod 26',
                                  matrix: inv.inverseMatrix,
                                  accentColor: p.accent,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    const SizedBox(height: 14),
                    _buildSectionCard(
                      context,
                      stepNumber: '03',
                      title: isEncrypt
                          ? 'Perkalian Blok: C = (K × P) mod 26'
                          : 'Perkalian Blok: P = (K⁻¹ × C) mod 26',
                      child: Column(
                        children: result.blockSteps.map((step) {
                          return Container(
                            width: double.infinity,
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: p.surfaceRecessed,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: p.border),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        'Blok ${step.blockIndex}: ${step.inputLetters} → ${step.inputVector}',
                                        style: AppTheme.mono.copyWith(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w700,
                                          color: p.textPrimary,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: p.accentSubtle,
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        '→ ${step.outputLetters}',
                                        style: AppTheme.mono.copyWith(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          color: p.accent,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                ...List.generate(step.rowEquations.length, (i) {
                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 3),
                                    child: Text(
                                      'Baris ${i + 1}: ${step.rowEquations[i]}',
                                      style: AppTheme.mono.copyWith(
                                        fontSize: 11.5,
                                        color: p.textSecondary,
                                      ),
                                    ),
                                  );
                                }),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 14),
                    // Final Output Summary
                    SurfaceCard(
                      padding: const EdgeInsets.all(16),
                      borderColor: p.borderStrong,
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  isEncrypt
                                      ? 'Hasil Akhir Ciphertext'
                                      : 'Hasil Akhir Plaintext',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: p.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                SelectableText(
                                  result.output,
                                  style: AppTheme.mono.copyWith(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 2.8,
                                    color: p.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          InkWell(
                            onTap: () {
                              Clipboard.setData(
                                ClipboardData(text: result.output),
                              );
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Hasil disalin ke clipboard'),
                                  duration: Duration(seconds: 2),
                                ),
                              );
                            },
                            borderRadius: BorderRadius.circular(10),
                            child: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: p.surfaceRecessed,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: p.border),
                              ),
                              child: Icon(
                                Icons.copy_rounded,
                                size: 18,
                                color: p.textPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSectionCard(
    BuildContext context, {
    required String stepNumber,
    required String title,
    required Widget child,
  }) {
    final p = context.palette;

    return SurfaceCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: p.surfaceRecessed,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: p.border),
                ),
                child: Text(
                  stepNumber,
                  style: AppTheme.mono.copyWith(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: p.textSecondary,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: p.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  Widget _kvRow(BuildContext context, String label, String value) {
    final p = context.palette;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 112,
          child: Text(
            label,
            style: TextStyle(fontSize: 12, color: p.textMuted),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: AppTheme.mono.copyWith(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: p.textPrimary,
            ),
          ),
        ),
      ],
    );
  }

  Widget _monoLine(BuildContext context, String text) {
    final p = context.palette;
    return Text(
      text,
      style: AppTheme.mono.copyWith(
        fontSize: 12,
        color: p.textSecondary,
        height: 1.45,
      ),
    );
  }
}

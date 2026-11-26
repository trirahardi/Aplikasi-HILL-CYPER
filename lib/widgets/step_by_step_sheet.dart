import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/hill_cipher.dart';
import '../theme/cyber_emerald_theme.dart';
import 'glass_widgets.dart';

/// Shows the step-by-step Hill Cipher calculation inside a frosted glass bottom sheet.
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
    final isEncrypt = result.isEncrypt;
    final inv = result.inverseDetails;

    return DraggableScrollableSheet(
      initialChildSize: 0.82,
      minChildSize: 0.45,
      maxChildSize: 0.94,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xF70A1D30), Color(0xFA06131F)],
            ),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            border: Border.all(color: CyberEmeraldColors.glassBorder),
          ),
          child: Column(
            children: [
              const SizedBox(height: 10),
              // Drag handle
              Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: CyberEmeraldColors.glassBorder,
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
                        gradient: CyberEmeraldColors.primaryGradient,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.functions_rounded,
                        size: 20,
                        color: CyberEmeraldColors.onPrimary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Langkah ${isEncrypt ? 'Enkripsi' : 'Dekripsi'}',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: CyberEmeraldColors.textPrimary,
                            ),
                          ),
                          Text(
                            'Hill Cipher ${result.size}×${result.size} • Mod 26 • Vektor Kolom',
                            style: const TextStyle(
                              fontSize: 12,
                              color: CyberEmeraldColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(
                        Icons.close_rounded,
                        color: CyberEmeraldColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1, color: CyberEmeraldColors.glassBorder),
              // Scrollable Steps Body
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
                  children: [
                    _buildSectionCard(
                      stepNumber: '1',
                      title: 'Pra-pemrosesan Teks',
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _kvRow('Input asli', result.rawInput),
                          const SizedBox(height: 6),
                          _kvRow('Hanya A–Z', result.cleanedInput),
                          const SizedBox(height: 6),
                          _kvRow(
                            'Setelah padding',
                            result.paddingCount > 0
                                ? '${result.paddedInput} (+${result.paddingCount} huruf X)'
                                : '${result.paddedInput} (tidak perlu padding)',
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            'Konversi huruf → angka (A=0, B=1, ..., Z=25):',
                            style: TextStyle(
                              fontSize: 12,
                              color: CyberEmeraldColors.textMuted,
                            ),
                          ),
                          const SizedBox(height: 6),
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
                                  color: CyberEmeraldColors.glassInnerCell,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: CyberEmeraldColors.glassBorder,
                                  ),
                                ),
                                child: Text(
                                  '$ch=$num',
                                  style: CyberEmeraldTheme.monoStyle.copyWith(
                                    fontSize: 12,
                                    color: CyberEmeraldColors.emeraldLight,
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
                        stepNumber: '2',
                        title: 'Matriks Kunci (K)',
                        child: MatrixDisplay(matrix: result.keyMatrix),
                      )
                    else if (inv != null)
                      _buildSectionCard(
                        stepNumber: '2',
                        title: 'Pencarian Matriks Invers (K⁻¹ mod 26)',
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            MatrixDisplay(
                              title: 'Matriks Kunci K:',
                              matrix: result.keyMatrix,
                            ),
                            const SizedBox(height: 12),
                            _monoLine(
                              'det(K) = ${inv.rawDeterminant} ≡ ${inv.detMod26} (mod 26)',
                            ),
                            const SizedBox(height: 4),
                            _monoLine(
                              'det(K)⁻¹ mod 26 = ${inv.detInverse}  (karena ${inv.detMod26} × ${inv.detInverse} = ${inv.detMod26 * inv.detInverse} ≡ 1 mod 26)',
                            ),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 14,
                              runSpacing: 12,
                              children: [
                                MatrixDisplay(
                                  title: 'Adjoin adj(K):',
                                  matrix: inv.adjugateMatrix,
                                  accentColor: CyberEmeraldColors.cyan,
                                ),
                                MatrixDisplay(
                                  title:
                                      'K⁻¹ = ${inv.detInverse} · adj(K) mod 26:',
                                  matrix: inv.inverseMatrix,
                                  accentColor: CyberEmeraldColors.emeraldLight,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    const SizedBox(height: 14),
                    _buildSectionCard(
                      stepNumber: '3',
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
                              color: CyberEmeraldColors.glassInnerCell,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: CyberEmeraldColors.glassBorder,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        'Blok ${step.blockIndex}: ${step.inputLetters} → ${step.inputVector}',
                                        style: CyberEmeraldTheme.monoStyle
                                            .copyWith(
                                              fontSize: 12.5,
                                              fontWeight: FontWeight.w700,
                                              color: CyberEmeraldColors
                                                  .textPrimary,
                                            ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: CyberEmeraldColors.validBg,
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        '→ ${step.outputLetters}',
                                        style: CyberEmeraldTheme.monoStyle
                                            .copyWith(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w700,
                                              color: CyberEmeraldColors
                                                  .emeraldLight,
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
                                      style: CyberEmeraldTheme.monoStyle
                                          .copyWith(
                                            fontSize: 11.5,
                                            color: CyberEmeraldColors
                                                .textSecondary,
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
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: CyberEmeraldColors.validBg,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: CyberEmeraldColors.emerald.withValues(
                            alpha: 0.45,
                          ),
                        ),
                      ),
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
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: CyberEmeraldColors.emeraldLight,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                SelectableText(
                                  result.output,
                                  style: CyberEmeraldTheme.monoStyle.copyWith(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 2.5,
                                    color: CyberEmeraldColors.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton.filledTonal(
                            onPressed: () {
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
                            style: IconButton.styleFrom(
                              backgroundColor:
                                  CyberEmeraldColors.glassFillStrong,
                              foregroundColor: CyberEmeraldColors.emeraldLight,
                            ),
                            icon: const Icon(Icons.copy_rounded, size: 18),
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

  Widget _buildSectionCard({
    required String stepNumber,
    required String title,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: CyberEmeraldColors.glassFill,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: CyberEmeraldColors.glassBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 24,
                height: 24,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: CyberEmeraldColors.validBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  stepNumber,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: CyberEmeraldColors.emeraldLight,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: CyberEmeraldColors.textPrimary,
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

  Widget _kvRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 112,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: CyberEmeraldColors.textMuted,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: CyberEmeraldTheme.monoStyle.copyWith(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: CyberEmeraldColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }

  Widget _monoLine(String text) {
    return Text(
      text,
      style: CyberEmeraldTheme.monoStyle.copyWith(
        fontSize: 12,
        color: CyberEmeraldColors.textSecondary,
        height: 1.4,
      ),
    );
  }
}

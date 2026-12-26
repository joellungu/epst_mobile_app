import 'package:flutter/material.dart';

class PaymentNoticeBanner extends StatelessWidget {
  const PaymentNoticeBanner({
    required this.prix,
    required this.expanded,
    required this.onToggle,
    required this.onClose,
    Key? key,
  }) : super(key: key);

  /// Total demandé au paiement, tel que fixé par l'administration.
  final double prix;
  final bool expanded;
  final VoidCallback onToggle;
  final VoidCallback onClose;

  static const double fraisMaintenance = 1;

  static String _montant(double valeur) {
    final nombre = valeur == valeur.roundToDouble()
        ? '${valeur.toInt()}'
        : valeur.toStringAsFixed(2).replaceAll('.', ',');
    return valeur >= 2 ? '$nombre dollars' : '$nombre dollar';
  }

  @override
  Widget build(BuildContext context) {
    final bool isTransactionOnly = prix <= fraisMaintenance;
    final String total = _montant(prix);
    final String maintenance = _montant(fraisMaintenance);
    final List<Color> gradientColors = isTransactionOnly
        ? const [Color(0xFFE3F2FD), Color(0xFFBBDEFB)]
        : const [Color(0xFFFFF8E1), Color(0xFFFFECB3)];
    final Color borderColor = isTransactionOnly
        ? const Color(0xFF64B5F6)
        : const Color(0xFFFFD54F);
    final Color accent =
        isTransactionOnly ? Colors.blue.shade800 : Colors.orange.shade800;
    final Color accentDark =
        isTransactionOnly ? Colors.blue.shade900 : Colors.orange.shade900;
    final Color iconBackground =
        isTransactionOnly ? Colors.blue.shade100 : Colors.orange.shade100;
    final Color shadowColor = (isTransactionOnly ? Colors.blue : Colors.orange)
        .withValues(alpha: 0.12);
    final IconData icon = isTransactionOnly
        ? Icons.receipt_long_outlined
        : Icons.payments_outlined;
    final String title = isTransactionOnly
        ? "Frais de maintenance"
        : "Formulaire payant";
    final String subtitle = !expanded
        ? total
        : isTransactionOnly
            ? "$total pour les frais de maintenance"
            : "Ce formulaire est payant (${_montant(prix - fraisMaintenance)}) "
                "+ $maintenance pour les frais de maintenance";
    final String detail = isTransactionOnly
        ? "Ce document est gratuit, mais $total est requis pour les frais de maintenance."
        : "Total à payer : $total, dont $maintenance pour les frais de maintenance.";

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradientColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: shadowColor,
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 4, 8),
            child: Row(
              children: [
                Container(
                  height: 40,
                  width: 40,
                  decoration: BoxDecoration(
                    color: iconBackground,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    icon,
                    color: accent,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: accentDark,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: expanded ? 12 : 11.5,
                          fontWeight: FontWeight.w600,
                          color: accent,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  constraints:
                      const BoxConstraints(minWidth: 36, minHeight: 36),
                  tooltip: expanded ? "Réduire" : "Développer",
                  onPressed: onToggle,
                  icon: Icon(
                    expanded
                        ? Icons.expand_less_rounded
                        : Icons.expand_more_rounded,
                    color: accent,
                  ),
                ),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  constraints:
                      const BoxConstraints(minWidth: 36, minHeight: 36),
                  tooltip: "Fermer",
                  onPressed: onClose,
                  icon: Icon(
                    Icons.close_rounded,
                    color: accent,
                  ),
                ),
              ],
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeInOut,
            child: expanded
                ? Padding(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                    child: Text(
                      detail,
                      style: TextStyle(
                        fontSize: 12.5,
                        height: 1.4,
                        color: accentDark,
                      ),
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}

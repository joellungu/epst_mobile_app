import 'package:flutter/material.dart';

const Color kDemandePrimaire = Color(0xFF0D47A1);

/// Bannière d'information reprenant le style du formulaire MGP.
class DemandeBanniere extends StatelessWidget {
  const DemandeBanniere({
    required this.titre,
    required this.sousTitre,
    this.icon = Icons.description_outlined,
    Key? key,
  }) : super(key: key);

  final String titre;
  final String sousTitre;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: kDemandePrimaire.withOpacity(0.06),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: kDemandePrimaire.withOpacity(0.25)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              height: 46,
              width: 46,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: kDemandePrimaire,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: Colors.white),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    titre,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    sousTitre,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.black54,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Titre de section avec icône, comme dans le formulaire MGP.
class DemandeTitreSection extends StatelessWidget {
  const DemandeTitreSection({
    required this.titre,
    required this.icon,
    Key? key,
  }) : super(key: key);

  final String titre;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: kDemandePrimaire),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            titre,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: kDemandePrimaire,
            ),
          ),
        ),
      ],
    );
  }
}

/// Style commun des champs de formulaire (identique au formulaire MGP).
InputDecoration decorationDemande(String label, IconData icon) {
  return InputDecoration(
    labelText: label,
    prefixIcon: Icon(icon, size: 20),
    filled: true,
    fillColor: Colors.grey.shade50,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(color: Colors.grey.shade300),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(color: Colors.grey.shade300),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: kDemandePrimaire, width: 1.4),
    ),
  );
}

Widget champDemande(
  TextEditingController controller,
  String label,
  IconData icon, {
  TextInputType? keyboardType,
  int? maxLines = 1,
  TextInputAction? textInputAction,
}) {
  return TextField(
    controller: controller,
    keyboardType: keyboardType,
    maxLines: maxLines,
    textInputAction: textInputAction,
    decoration: decorationDemande(label, icon),
  );
}

Widget champSelectionDemande({
  required String label,
  required IconData icon,
  required String? value,
  required String hint,
  required VoidCallback onTap,
}) {
  final hasValue = value != null && value.trim().isNotEmpty;
  return InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(10),
    child: InputDecorator(
      decoration: decorationDemande(label, icon),
      child: Text(
        hasValue ? value : hint,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 14,
          color: hasValue ? Colors.black87 : Colors.black54,
        ),
      ),
    ),
  );
}

Widget dropdownDemande<T>({
  required String label,
  required IconData icon,
  required T value,
  required List<DropdownMenuItem<T>> items,
  required ValueChanged<T?> onChanged,
}) {
  return DropdownButtonFormField<T>(
    value: value,
    isExpanded: true,
    decoration: decorationDemande(label, icon),
    onChanged: onChanged,
    items: items,
  );
}

Widget choixDemande({
  required String label,
  required List<String> valeurs,
  required String? selection,
  required ValueChanged<String> onSelected,
}) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: const EdgeInsets.only(left: 4, bottom: 6),
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Colors.black54,
          ),
        ),
      ),
      Wrap(
        spacing: 10,
        runSpacing: 6,
        children: valeurs.map((valeur) {
          final actif = selection == valeur;
          return ChoiceChip(
            label: Text(valeur),
            selected: actif,
            selectedColor: kDemandePrimaire.withOpacity(0.15),
            labelStyle: TextStyle(
              color: actif ? kDemandePrimaire : Colors.black87,
              fontWeight: actif ? FontWeight.bold : FontWeight.normal,
            ),
            onSelected: (_) => onSelected(valeur),
          );
        }).toList(),
      ),
    ],
  );
}

Widget boutonPrincipalDemande({
  required String label,
  required IconData icon,
  required VoidCallback? onPressed,
}) {
  return ElevatedButton(
    style: ElevatedButton.styleFrom(
      backgroundColor: kDemandePrimaire,
      foregroundColor: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 15),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
      ),
    ),
    onPressed: onPressed,
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon),
        const SizedBox(width: 8),
        Text(
          label,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    ),
  );
}

Widget boutonSecondaireDemande({
  required String label,
  required IconData icon,
  required VoidCallback? onPressed,
}) {
  return OutlinedButton.icon(
    style: OutlinedButton.styleFrom(
      foregroundColor: kDemandePrimaire,
      padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 12),
      side: BorderSide(color: kDemandePrimaire.withOpacity(0.45)),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
      ),
    ),
    onPressed: onPressed,
    icon: Icon(icon, size: 20),
    label: Text(
      label,
      style: const TextStyle(fontWeight: FontWeight.w600),
    ),
  );
}

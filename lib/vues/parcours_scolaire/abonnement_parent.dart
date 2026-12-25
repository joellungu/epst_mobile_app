import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'package:smart_keslassi_parent/utils/paiement_controller.dart';
import 'package:smart_keslassi_parent/utils/environnement.dart';
import 'package:smart_keslassi_parent/utils/payement.dart';

enum StatutAbonnement { actif, absent, inconnu }

/// Contrôle de l'abonnement annuel obligatoire de l'espace parent.
///
/// L'abonnement est lié au matricule de l'élève et à son année scolaire. C'est
/// le serveur qui l'enregistre, une fois le paiement confirmé par FlexPay.
class AbonnementParent {
  AbonnementParent._();

  static final GetStorage _box = boiteParent();

  static String _cle(Map eleve) =>
      "abonnementParent${eleve['numeroIdentifiant']}${eleve['anneescolaire']}";

  /// Interroge le serveur. Une panne réseau donne [StatutAbonnement.inconnu]
  /// et jamais [StatutAbonnement.absent], pour ne pas faire payer deux fois.
  static Future<StatutAbonnement> verifier(Map eleve) async {
    // Abonnement déjà confirmé pour cette année : accessible hors connexion.
    if (_box.read(_cle(eleve)) == true) return StatutAbonnement.actif;
    try {
      final String matricule = Uri.encodeComponent(
        "${eleve['numeroIdentifiant']}",
      );
      final String annee = Uri.encodeComponent("${eleve['anneescolaire']}");
      final response = await http
          .get(Uri.parse("${EnvironnementParent.urlServeur}abonnements/$matricule/$annee"))
          .timeout(const Duration(seconds: 20));
      if (response.statusCode == 404) return StatutAbonnement.absent;
      if (response.statusCode != 200) return StatutAbonnement.inconnu;
      final data = jsonDecode(response.body);
      if (data is Map && data['status'] == true) {
        await _box.write(_cle(eleve), true);
        return StatutAbonnement.actif;
      }
      return StatutAbonnement.absent;
    } catch (_) {
      return StatutAbonnement.inconnu;
    }
  }

  /// Renvoie `true` si l'élève peut être consulté ; propose le paiement sinon.
  static Future<bool> exiger(BuildContext context, Map eleve) async {
    final messenger = ScaffoldMessenger.of(context);
    void message(String texte) {
      messenger.showSnackBar(SnackBar(content: Text(texte)));
    }

    final bool incomplet = ['numeroIdentifiant', 'anneescolaire'].any(
      (c) => '${eleve[c] ?? ''}'.trim().isEmpty,
    );
    if (incomplet) {
      message("Dossier incomplet : retirez l'élève puis ajoutez-le à nouveau.");
      return false;
    }

    final StatutAbonnement statut = await verifier(eleve);
    if (statut == StatutAbonnement.actif) return true;
    if (statut == StatutAbonnement.inconnu) {
      message("Impossible de vérifier l'abonnement. Vérifiez votre réseau.");
      return false;
    }
    if (!context.mounted) return false;

    if (!Get.isRegistered<PaieController>()) Get.put(PaieController());

    final Map demande = {
      "numeroIdentifiant": eleve['numeroIdentifiant'],
      "anneescolaire": eleve['anneescolaire'],
      "status": true,
      "type": "Abonnement parent",
      "typeDescription":
          "Abonnement annuel donnant accès aux parents aux informations de "
          "l'élève dont ils ont la charge.",
    };
    bool paye = false;
    await showDialog<void>(
      context: context,
      builder: (_) => Dialog(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(15),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "Abonnement annuel ${eleve['anneescolaire']} obligatoire",
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              PayementMethode(
                demande,
                1,
                () => paye = true,
                "Abonnement",
                "Abonnement",
              ),
            ],
          ),
        ),
      ),
    );

    if (paye) {
      await _box.write(_cle(eleve), true);
      return true;
    }

    // "reference" n'est renseignée que si une demande de paiement est partie.
    // La réponse a pu se perdre alors que le parent a validé sur son téléphone.
    if (demande['reference'] == null) return false;
    message("Vérification du paiement en cours…");
    for (int i = 0; i < 6; i++) {
      await Future<void>.delayed(const Duration(seconds: 5));
      if (await verifier(eleve) == StatutAbonnement.actif) return true;
    }
    message(
      "Paiement non confirmé. Si vous avez été débité, patientez quelques "
      "minutes puis rouvrez l'élève, sans payer à nouveau.",
    );
    return false;
  }
}

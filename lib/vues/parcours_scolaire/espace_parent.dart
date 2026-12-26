import 'dart:convert';

import 'package:epst_app/vues/parcours_scolaire/abonnement_parent.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'package:smart_keslassi_parent/pages/eleves/anneescolaire.dart';
import 'package:smart_keslassi_parent/pages/eleves/conduite.dart';
import 'package:smart_keslassi_parent/utils/environnement.dart';
import 'package:smart_keslassi_parent/utils/photo_eleve.dart';
import 'package:smart_keslassi_parent/pages/eleves/cours_points/periode.dart';
import 'package:smart_keslassi_parent/pages/eleves/frais/frais.dart';
import 'package:smart_keslassi_parent/pages/eleves/presence.dart';
import 'package:smart_keslassi_parent/pages/eleves/profile/profil.dart';

/// Onglet "Parcours scolaire" de l'espace élève.
///
/// Un parent pouvant gérer plusieurs enfants, on affiche d'abord la liste des
/// élèves enregistrés. La page d'accueil (actions) n'apparaît qu'après la
/// sélection d'un élève.
class EspaceParent extends StatefulWidget {
  const EspaceParent({super.key});

  @override
  State<EspaceParent> createState() => _EspaceParentState();
}

class _EspaceParentState extends State<EspaceParent> {
  final GetStorage box = boiteParent();
  final RxList<Map> eleves = <Map>[].obs;

  bool _loading = false;
  bool _verification = false;

  @override
  void initState() {
    super.initState();
    _loadEleves();
  }

  void _loadEleves() {
    final List data = box.read("eleves") ?? [];
    eleves.assignAll(
      data
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList(),
    );
  }

  Future<void> _persist() async {
    await box.write("eleves", eleves.toList());
  }

  String _nomComplet(Map e) {
    final parts = [e['nom'], e['postnom'], e['prenom']]
        .where((p) => p != null && '$p'.trim().isNotEmpty)
        .map((p) => '$p'.trim());
    return parts.isEmpty ? "Élève" : parts.join(" ");
  }

  void _showAddEleveDialog() {
    final TextEditingController code = TextEditingController();
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text("Ajouter un élève"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "Saisissez le matricule (identifiant) remis par l'école.",
                style: TextStyle(fontSize: 13),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: code,
                autofocus: true,
                decoration: const InputDecoration(
                  labelText: "Identifiant élève",
                  prefixIcon: Icon(Icons.badge_outlined),
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text("Annuler"),
            ),
            ElevatedButton(
              onPressed: () {
                final value = code.text.trim();
                if (value.isEmpty) return;
                Navigator.of(dialogContext).pop();
                _fetchEleve(value);
              },
              child: const Text("Rechercher"),
            ),
          ],
        );
      },
    );
  }

  Future<void> _fetchEleve(String identifiant) async {
    setState(() => _loading = true);
    try {
      final url = Uri.parse(
        "${EnvironnementParent.urlServeur}eleve/numeroIdentifiant/${Uri.encodeComponent(identifiant)}",
      );
      final response = await http.get(
        url,
        headers: {"Content-Type": "application/json"},
      );
      if (!mounted) return;
      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        Map? eleve;
        if (decoded is Map) {
          eleve = Map<String, dynamic>.from(decoded);
        } else if (decoded is List &&
            decoded.isNotEmpty &&
            decoded.first is Map) {
          eleve = Map<String, dynamic>.from(decoded.first as Map);
        }
        if (eleve == null) {
          _showMessage("Aucun élève trouvé pour ce matricule.");
          return;
        }
        final Map data = eleve;
        final bool exist = eleves.any(
          (e) =>
              '${e['numeroIdentifiant']}' == '${data['numeroIdentifiant']}' &&
              '${e['anneescolaire']}' == '${data['anneescolaire']}',
        );
        if (exist) {
          _showMessage("Cet élève est déjà enregistré.");
          return;
        }
        eleves.add(data);
        await _persist();
        _showMessage("Élève ajouté avec succès.");
        await _ouvrirEleve(data);
      } else if (response.statusCode == 404) {
        _showMessage("Élève introuvable. Vérifiez le matricule.");
      } else {
        _showMessage("Erreur: ${response.statusCode}");
      }
    } catch (e) {
      if (mounted) {
        _showMessage("Connexion impossible. Vérifiez votre réseau.");
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  /// N'ouvre l'espace d'un élève que si son abonnement annuel est actif.
  Future<void> _ouvrirEleve(Map eleve) async {
    if (_verification) return;
    setState(() => _verification = true);
    try {
      final bool autorise = await AbonnementParent.exiger(context, eleve);
      if (autorise && mounted) Get.to(() => EspaceEleve(eleve: eleve));
    } finally {
      if (mounted) setState(() => _verification = false);
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _confirmRemove(Map eleve) async {
    final bool? ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text("Retirer cet élève ?"),
        content: Text(_nomComplet(eleve)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(c).pop(false),
            child: const Text("Annuler"),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(c).pop(true),
            child: const Text("Retirer"),
          ),
        ],
      ),
    );
    if (ok != true) return;
    eleves.remove(eleve);
    await _persist();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Repere permanent de recette ; rien en production.
      bottomNavigationBar:
          EnvironnementParent.estRecette
              ? const SafeArea(top: false, child: BandeauRecette())
              : null,
      body: Obx(() {
        if (eleves.isEmpty) {
          return _emptyState();
        }
        return Column(
          children: [
            _header(),
            if (_verification) const LinearProgressIndicator(),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: eleves.length,
                separatorBuilder: (context, index) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final Map eleve = eleves[index];
                  return Card(
                    margin: EdgeInsets.zero,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      leading: PhotoEleve(
                        eleve['numeroIdentifiant'],
                        rayon: 22,
                      ),
                      title: Text(
                        _nomComplet(eleve),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      subtitle: Text(
                        "${eleve['classe'] ?? ''}",
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.blue.shade700,
                        ),
                      ),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                      onTap: () => _ouvrirEleve(eleve),
                      onLongPress: () => _confirmRemove(eleve),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      }),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _loading ? null : _showAddEleveDialog,
        icon: _loading
            ? const SizedBox(
                height: 18,
                width: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(Icons.person_add_alt),
        label: const Text("Ajouter un élève"),
      ),
    );
  }

  Widget _header() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      color: Colors.grey.shade100,
      child: Column(
        children: [
          Image.asset(
            "assets/logo_min_edu_nc.png",
            height: 60,
            fit: BoxFit.contain,
          ),
          const SizedBox(height: 6),
          const Text(
            "Mes élèves",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const Text(
            "Sélectionnez un enfant pour suivre sa scolarité",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _emptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              "assets/logo_min_edu_nc.png",
              height: 120,
              fit: BoxFit.contain,
            ),
            const SizedBox(height: 16),
            const Text(
              "Aucun élève enregistré",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              "Ajoutez le matricule de votre enfant pour suivre son évolution "
              "tout au long de sa scolarité.",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: Colors.grey),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _loading ? null : _showAddEleveDialog,
              icon: const Icon(Icons.person_add_alt),
              label: const Text("Ajouter un élève"),
            ),
          ],
        ),
      ),
    );
  }
}

/// Tableau de bord d'un élève sélectionné.
class EspaceEleve extends StatefulWidget {
  final Map eleve;
  const EspaceEleve({super.key, required this.eleve});

  @override
  State<EspaceEleve> createState() => _EspaceEleveState();
}

class _EspaceEleveState extends State<EspaceEleve> {
  Map get eleve => widget.eleve;

  /// Années scolaires de l'école ; celle de l'élève est choisie par défaut.
  List<String> _annees = [];
  String? _annee;

  @override
  void initState() {
    super.initState();
    final String annee = _champ('anneescolaire');
    if (annee.isNotEmpty) {
      _annee = annee;
      _annees = [annee];
    }
    _chargerAnnees();
  }

  String _champ(String cle) => '${eleve[cle] ?? ''}'.trim();

  Future<void> _chargerAnnees() async {
    final String cleEcole = _champ('cleEcole');
    if (cleEcole.isEmpty) return;
    try {
      final List data = await Anneescolaire(eleve).getAllCours(cleEcole);
      if (!mounted) return;
      // L'abonnement couvre l'année de l'élève : une année plus récente demande
      // un nouvel abonnement, elle n'est donc pas proposée ici.
      final String limite = _champ('anneescolaire');
      final Set<String> annees = {
        ..._annees,
        for (final a in data)
          if (a is Map && '${a['anneescolaire'] ?? ''}'.trim().isNotEmpty)
            if (limite.isEmpty ||
                '${a['anneescolaire']}'.trim().compareTo(limite) <= 0)
              '${a['anneescolaire']}'.trim(),
      };
      setState(() {
        _annees = annees.toList()..sort((a, b) => b.compareTo(a));
        if (_annee == null && _annees.isNotEmpty) _annee = _annees.first;
      });
    } catch (_) {
      // Hors connexion : on garde l'année enregistrée avec l'élève.
    }
  }

  void _ouvrir(Widget Function(String annee) page) {
    final String? annee = _annee;
    final bool incomplet =
        ['cle', 'cleEcole', 'classe'].any((c) => _champ(c).isEmpty);
    if (incomplet || annee == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            incomplet
                ? "Dossier incomplet : retirez l'élève puis ajoutez-le à nouveau."
                : "Aucune année scolaire disponible. Vérifiez votre réseau.",
          ),
        ),
      );
      return;
    }
    Get.to(() => page(annee));
  }

  String get _nomComplet {
    final parts = [eleve['nom'], eleve['postnom'], eleve['prenom']]
        .where((p) => p != null && '$p'.trim().isNotEmpty)
        .map((p) => '$p'.trim());
    return parts.isEmpty ? "Élève" : parts.join(" ");
  }

  @override
  Widget build(BuildContext context) {
    final List<({String titre, IconData icone, Widget Function(String) page})>
    actions = [
      (
        titre: "Cours & cotes",
        icone: Icons.school_outlined,
        page: (annee) => Periode(eleve, annee),
      ),
      (
        titre: "Présence",
        icone: Icons.fact_check_outlined,
        page: (annee) => PresenceEleve(eleve, annee),
      ),
      (
        titre: "Conduite",
        icone: Icons.emoji_people_outlined,
        page: (annee) => ConduiteEleve(eleve, annee),
      ),
      (
        titre: "Frais scolaires",
        icone: Icons.receipt_long_outlined,
        page: (annee) => Frais(eleve, annee),
      ),
      (
        titre: "Profil",
        icone: Icons.badge_outlined,
        page: (_) => Profil(eleve),
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text("Espace élève"),
        bottom: const BandeauRecette(),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                PhotoEleve(eleve['numeroIdentifiant'], rayon: 32),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _nomComplet,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        "${eleve['classe'] ?? ''}",
                        style: const TextStyle(fontSize: 12),
                      ),
                      if (_annees.isNotEmpty)
                        DropdownButton<String>(
                          value: _annee,
                          isDense: true,
                          underline: const SizedBox.shrink(),
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.black87,
                          ),
                          items: [
                            for (final a in _annees)
                              DropdownMenuItem(
                                value: a,
                                child: Text("Année $a"),
                              ),
                          ],
                          onChanged: (a) => setState(() => _annee = a),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Image.asset(
                  "assets/logo_min_edu_nc.png",
                  height: 40,
                  fit: BoxFit.contain,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.1,
            children: List.generate(actions.length, (index) {
              final action = actions[index];
              return Card(
                elevation: 1,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => _ouvrir(action.page),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        action.icone,
                        size: 38,
                        color: Colors.blue,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        action.titre,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

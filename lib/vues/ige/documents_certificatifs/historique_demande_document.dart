import 'dart:convert' show utf8, latin1;

import 'package:epst_app/vues/ige/documents_certificatifs/document_certificatif_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

class HistoriqueDemandeDocument extends StatefulWidget {
  const HistoriqueDemandeDocument({Key? key}) : super(key: key);

  @override
  State<StatefulWidget> createState() {
    return _HistoriqueDemandeDocument();
  }
}

class _HistoriqueDemandeDocument extends State<HistoriqueDemandeDocument> {
  final DemandeDocumentController demandeDocumentController = Get.find();
  final GetStorage _box = GetStorage();

  List<Map<String, dynamic>> _demandes = [];
  final Map<String, Map<String, dynamic>> _statuts = {};
  bool _chargement = true;
  String _filtre = 'tous';

  static const Color _primaire = Color(0xFF0D47A1);

  @override
  void initState() {
    super.initState();
    _chargerDepuisStockage();
    _rafraichirStatuts();
  }

  void _chargerDepuisStockage() {
    final dynamic brut = _box.read('historique_document');
    final liste = <Map<String, dynamic>>[];
    if (brut is List) {
      for (final element in brut) {
        if (element is Map) {
          liste.add(Map<String, dynamic>.from(element));
        }
      }
    }
    _demandes = liste.reversed.toList();
    _chargement = false;
    if (mounted) setState(() {});
  }

  Future<void> _rafraichirStatuts() async {
    for (final demande in _demandes) {
      final id = '${demande['id'] ?? ''}'.trim();
      if (id.isEmpty || id == 'null') continue;
      try {
        final statut = await demandeDocumentController.getStatus(id);
        if (statut is Map) {
          _statuts[id] = Map<String, dynamic>.from(statut);
        }
      } catch (_) {
        // On conserve le statut local en cas d'erreur reseau.
      }
    }
    if (mounted) setState(() {});
  }

  Future<void> _rafraichir() async {
    setState(() => _chargement = true);
    _chargerDepuisStockage();
    await _rafraichirStatuts();
  }

  String _texte(Map<String, dynamic> data, List<String> keys, {String fallback = ''}) {
    for (final key in keys) {
      final value = data[key];
      if (value != null && value.toString().trim().isNotEmpty) {
        return value.toString().trim();
      }
    }
    return fallback;
  }

  String _textePropre(dynamic value) {
    final texte = value?.toString() ?? '';
    if (texte.contains('Ã') || texte.contains('Â')) {
      try {
        return utf8.decode(latin1.encode(texte));
      } catch (_) {
        return texte;
      }
    }
    return texte;
  }

  int _statutDe(Map<String, dynamic> demande) {
    final id = '${demande['id'] ?? ''}'.trim();
    final serveur = _statuts[id];
    final brut = serveur != null ? serveur['valider'] : (demande['valider'] ?? demande['status']);
    if (brut is int) return brut;
    return int.tryParse('${brut ?? 0}') ?? 0;
  }

  String _statutLabel(int statut) {
    switch (statut) {
      case 1:
        return 'Validé';
      case 2:
        return 'Refusé';
      case 3:
        return 'Expiré';
      default:
        return 'En attente';
    }
  }

  Color _statutCouleur(int statut) {
    switch (statut) {
      case 1:
        return const Color(0xFF2E7D32);
      case 2:
        return const Color(0xFFC62828);
      case 3:
        return const Color(0xFFEF6C00);
      default:
        return const Color(0xFF1565C0);
    }
  }

  IconData _statutIcone(int statut) {
    switch (statut) {
      case 1:
        return Icons.verified_rounded;
      case 2:
        return Icons.cancel_rounded;
      case 3:
        return Icons.timer_off_rounded;
      default:
        return Icons.hourglass_top_rounded;
    }
  }

  String _nomComplet(Map<String, dynamic> demande) {
    final parts = [
      _texte(demande, ['nom']),
      _texte(demande, ['postnom']),
      _texte(demande, ['prenom']),
    ].where((element) => element.isNotEmpty).toList();
    return parts.join(' ');
  }

  List<Map<String, dynamic>> _demandesFiltrees() {
    if (_filtre == 'tous') return _demandes;
    return _demandes.where((demande) {
      final statut = _statutDe(demande);
      if (_filtre == 'attente') return statut == 0;
      if (_filtre == 'valide') return statut == 1;
      if (_filtre == 'refuse') return statut == 2;
      if (_filtre == 'expire') return statut == 3;
      return true;
    }).toList();
  }

  int _compter(int statut) =>
      _demandes.where((demande) => _statutDe(demande) == statut).length;

  @override
  Widget build(BuildContext context) {
    final filtrees = _demandesFiltrees();
    final enAttente = _compter(0);
    final valides = _compter(1);
    final refusees = _compter(2);

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FB),
      appBar: AppBar(
        title: const Text(
          "Validation documents",
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        backgroundColor: Colors.white,
        foregroundColor: _primaire,
        elevation: 0,
        actions: [
          IconButton(
            tooltip: "Actualiser",
            onPressed: _rafraichir,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _rafraichir,
        color: _primaire,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 24),
          children: [
            _enteteStats(enAttente: enAttente, valides: valides, refusees: refusees),
            const SizedBox(height: 14),
            _filtres(),
            const SizedBox(height: 12),
            if (_chargement)
              const Padding(
                padding: EdgeInsets.only(top: 60),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (filtrees.isEmpty)
              _etatVide()
            else
              ...filtrees.map(_carteDemande),
          ],
        ),
      ),
    );
  }

  Widget _enteteStats({
    required int enAttente,
    required int valides,
    required int refusees,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0D47A1), Color(0xFF1976D2)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: _primaire.withAlpha(50),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: Colors.white.withAlpha(35),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.fact_check_outlined,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Suivi de mes demandes",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      "Consultez l'état de validation de vos documents",
                      style: TextStyle(color: Colors.white70, fontSize: 11.5),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _miniStat("Total", _demandes.length, Colors.white),
              const SizedBox(width: 8),
              _miniStat("En attente", enAttente, const Color(0xFFFFE082)),
              const SizedBox(width: 8),
              _miniStat("Validés", valides, const Color(0xFFA5D6A7)),
              const SizedBox(width: 8),
              _miniStat("Refusés", refusees, const Color(0xFFEF9A9A)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _miniStat(String label, int valeur, Color couleur) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
        decoration: BoxDecoration(
          color: Colors.white.withAlpha(30),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white24),
        ),
        child: Column(
          children: [
            Text(
              '$valeur',
              style: TextStyle(
                color: couleur,
                fontSize: 18,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Colors.white70, fontSize: 9.5),
            ),
          ],
        ),
      ),
    );
  }

  Widget _filtres() {
    final options = [
      ['tous', 'Toutes'],
      ['attente', 'En attente'],
      ['valide', 'Validées'],
      ['refuse', 'Refusées'],
      ['expire', 'Expirées'],
    ];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: options.map((option) {
          final actif = _filtre == option[0];
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(option[1]),
              selected: actif,
              selectedColor: _primaire,
              backgroundColor: Colors.white,
              side: BorderSide(color: actif ? _primaire : Colors.grey.shade300),
              labelStyle: TextStyle(
                color: actif ? Colors.white : Colors.black87,
                fontWeight: actif ? FontWeight.w700 : FontWeight.w500,
                fontSize: 12,
              ),
              onSelected: (_) => setState(() => _filtre = option[0]),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _etatVide() {
    return Padding(
      padding: const EdgeInsets.only(top: 60),
      child: Column(
        children: [
          Container(
            width: 88,
            height: 88,
            decoration: BoxDecoration(
              color: _primaire.withAlpha(15),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.folder_open_rounded,
              size: 44,
              color: _primaire.withAlpha(150),
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            "Aucune demande dans cette catégorie",
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: Color(0xFF334155),
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            "Vos demandes de documents apparaîtront ici.",
            style: TextStyle(fontSize: 12.5, color: Colors.black54),
          ),
        ],
      ),
    );
  }

  Widget _carteDemande(Map<String, dynamic> demande) {
    final statut = _statutDe(demande);
    final couleur = _statutCouleur(statut);
    final type = _textePropre(_texte(
      demande,
      ['documenrDemande'],
      fallback: 'Document',
    ));
    final date = _texte(demande, ['datedemande', 'dateDemande', 'date']);
    final reference = _texte(demande, ['reference', 'matricule']);
    final id = '${demande['id'] ?? ''}';
    final serveur = _statuts[id];
    final raison = _texte(serveur ?? demande, ['raison']);
    final nom = _nomComplet(demande);
    final ecole = _texte(demande, ['ecole']);
    final annee = _texte(demande, ['annee']);
    final province = _texte(demande, ['provinceEducationnel', 'provinceEcole']);
    final telephone = _texte(demande, ['telephone']);
    final assistant = _texte(demande, ['assistantNom']);
    final assistantComplet = [
      assistant,
      _texte(demande, ['assistantPostnom']),
      _texte(demande, ['assistantPrenom']),
    ].where((element) => element.isNotEmpty).join(' ');
    final estDemandeAssistee =
        _texte(demande, ['demandeurType']).toLowerCase().contains('assist') ||
            assistantComplet.isNotEmpty;
    final sourceProcuration = serveur ?? demande;
    final hasProcuration = sourceProcuration['hasProcuration'] == true ||
        demande['hasProcuration'] == true;
    final procurationNom = _texte(sourceProcuration, ['procurationNom']);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade200),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(8),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Column(
            children: [
              Container(
                height: 4,
                color: couleur,
              ),
              Theme(
                data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                child: ExpansionTile(
                  tilePadding: const EdgeInsets.fromLTRB(14, 8, 10, 8),
                  childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                  leading: Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: couleur.withAlpha(22),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.description_rounded,
                      color: couleur,
                    ),
                  ),
                  title: Text(
                    type,
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (date.isNotEmpty)
                          Text(
                            date,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.black54,
                            ),
                          ),
                        if (reference.isNotEmpty)
                          Text(
                            "Réf. : $reference",
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: Colors.black45,
                            ),
                          ),
                        const SizedBox(height: 6),
                        _badgeStatut(statut),
                      ],
                    ),
                  ),
                  children: [
                    if (statut == 0)
                      _messageStatut(
                        icone: Icons.hourglass_top_rounded,
                        couleur: const Color(0xFFF59E0B),
                        message:
                            "Votre demande est en attente de validation par l'administration.",
                      ),
                    if (statut == 1)
                      _messageStatut(
                        icone: Icons.check_circle_rounded,
                        couleur: const Color(0xFF2E7D32),
                        message:
                            "Document validé. Passez à l'imprimerie de Kinshasa pour le retrait.",
                      ),
                    if (statut == 2)
                      _messageStatut(
                        icone: Icons.error_rounded,
                        couleur: const Color(0xFFC62828),
                        message: raison.isEmpty
                            ? "Demande refusée."
                            : "Demande refusée. Raison : $raison",
                      ),
                    if (statut == 3)
                      _messageStatut(
                        icone: Icons.timer_off_rounded,
                        couleur: const Color(0xFFEF6C00),
                        message: "Cette demande a expiré.",
                      ),
                    const SizedBox(height: 10),
                    _ligneDetail("Demandeur", nom),
                    _ligneDetail("Établissement", ecole),
                    _ligneDetail("Année scolaire", annee),
                    _ligneDetail("Province éducationnelle", province),
                    _ligneDetail("Téléphone", telephone),
                    if (assistantComplet.isNotEmpty)
                      _ligneDetail(
                        "Déposée en assistance par",
                        "$assistantComplet"
                            "${_texte(demande, ['assistantAffinite']).isEmpty ? '' : ' (${_texte(demande, ['assistantAffinite'])})'}",
                      ),
                    if (estDemandeAssistee)
                      _ligneDetail(
                        "Procuration",
                        hasProcuration
                            ? "Jointe${procurationNom.isEmpty ? '' : ' : $procurationNom'}"
                            : "Non jointe",
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _badgeStatut(int statut) {
    final couleur = _statutCouleur(statut);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: couleur.withAlpha(20),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: couleur.withAlpha(70)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(_statutIcone(statut), size: 14, color: couleur),
          const SizedBox(width: 5),
          Text(
            _statutLabel(statut),
            style: TextStyle(
              color: couleur,
              fontSize: 11.5,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  Widget _messageStatut({
    required IconData icone,
    required Color couleur,
    required String message,
  }) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: couleur.withAlpha(16),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: couleur.withAlpha(50)),
      ),
      child: Row(
        children: [
          Icon(icone, color: couleur, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(fontSize: 12.5, height: 1.35),
            ),
          ),
        ],
      ),
    );
  }

  Widget _ligneDetail(String label, String valeur) {
    if (valeur.trim().isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 135,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.black54,
              ),
            ),
          ),
          Expanded(
            child: Text(
              valeur,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1E293B),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

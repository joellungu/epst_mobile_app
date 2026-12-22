import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:epst_app/main.dart';
import 'package:epst_app/utils/connexion.dart';
import 'package:epst_app/vues/ige/recherche_annee.dart';
import 'package:epst_app/vues/ige/recherche_ecole.dart';
import 'package:epst_app/widgets/demande_form_style.dart';
import 'package:epst_app/widgets/paiement.dart';
import 'package:epst_app/widgets/procuration_section.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';
import 'document_certificatif_controller.dart';
import 'payment_notice_banner.dart';

class DemandeDocumentsFormulaire extends StatefulWidget {
  String? titre;
  //
  DemandeDocumentsFormulaire(this.titre, {Key? key}) : super(key: key);
  //
  @override
  State<StatefulWidget> createState() {
    return _DemandeDocument();
  }
}

class _DemandeDocument extends State<DemandeDocumentsFormulaire> {
  //
  TextEditingController nom = TextEditingController();
  TextEditingController postnom = TextEditingController();
  TextEditingController prenom = TextEditingController();
  TextEditingController nom_pere = TextEditingController();
  TextEditingController nom_mere = TextEditingController();
  TextEditingController telephone = TextEditingController();
  TextEditingController adresse = TextEditingController();
  TextEditingController lieu_de_naissance = TextEditingController();
  final TextEditingController assistantNom = TextEditingController();
  final TextEditingController assistantPostnom = TextEditingController();
  final TextEditingController assistantPrenom = TextEditingController();
  final TextEditingController assistantTelephone = TextEditingController();
  String? demandeurMode = "Pour moi-même";
  ProcurationDocument? procuration;
  String affiniteAssistant = "Parents";
  final List<String> affinitesAssistant = [
    "Parents",
    "Amis",
    "Collègue",
    "Voisin",
    "Connaissance",
    "Autre",
  ];
  Map<String, double> tarifsDocuments = {};
  List genres = ["Homme", "Femme"];
  int genre = 0;
  //
  List types = [
    "Attestation d'équivalence",
    "Attestation de non délivrance de diplôme",
    "Attestation reussite (EXETAT)",
    "Brevet de spécialisation professionnelle et pédagogique",
    "Brevet professionnel",
    "Bulletin scolaire",
    "Certificat d'aptitude professionnelle en enseignement",
    "Certificat d'étude primaire",
    "Certificat de réussite à l'examen d'état",
    "Diplôme d'aptitude professionnelle",
    "Diplôme d'etat",
    "Note d'acquis de droit",
    "Performance par épreuve et par établissement",
    "Releve de côtes",
  ];
  static const Set<String> _documentsNonPayants = {
    "Performance par épreuve et par établissement",
  };
  static const double _fraisTransfertMaintenance = 1;
  static const double _prixDocumentPayant = 7;

  bool _estDocumentNonPayant(int index) {
    if (index < 0 || index >= types.length) return false;
    return _documentsNonPayants.contains(types[index]);
  }

  double _prixTotalDocument(int index) {
    if (index >= 0 && index < types.length) {
      final tarif = tarifsDocuments["${types[index]}"];
      if (tarif != null) return tarif;
    }
    final double prixBase =
        _estDocumentNonPayant(index) ? 0 : _prixDocumentPayant;
    return prixBase + _fraisTransfertMaintenance;
  }

  Future<void> _chargerTarifsDocuments() async {
    final tarifs = await Connexion.getTarifsDocuments();
    if (!mounted || tarifs.isEmpty) return;
    setState(() => tarifsDocuments = tarifs);
  }
  //
  List listeOptions = [
    "LATIN-PHILOSOPHIE,101",
    "MATHEMATIQUE-PHYSIQUE,102",
    "CHIMIE-BIOLOGIE,103",
    "LATIN-GREC,104",
    "LATIN-MATHEMATIQUE,105",
    "SCIENCES,106",
    "PEDAGOGIE GENERALE,201",
    "EDUCATION PHYSIQUE,202",
    "NORMALE,203",
    "PEDAGOGIE MATERNELLE,204",
    "COMMERCIALE ET GESTION,301",
    "SECRETARIAT-ADMINISTRATION,302",
    "SOCIALE,401",
    "ARTS PLASTIQUES,501",
    "ARTS DRAMATIQUES,502",
    "MUSIQUE,503",
    "ESTHETIQUE & COIFFURE,504",
    "COIFFURE,505",
    "COUPE-COUTURE,601",
    "HOTESSE D'ACCUEIL,701",
    "HOTELLERIE & RESTAURATION,702",
    "TOURISME,704",
    "AGRICULTURE GENERALE,801",
    "PECHE ET NAVIGATION,802",
    "VETERINAIRE,803",
    "INDUSTRIES AGRICOLES,804",
    "NUTRITION,805",
    "FORESTERIE,806",
    "MECANIQUE GENERALE,901",
    "MECANIQUE MACHINES-OUTILS,902",
    "ELECTRICITE,903",
    "CONSTRUCTION,904",
    "CHIMIE INDUSTRIELLE,905",
    "ELECTRONIQUE,906",
    "IMPRIMERIE,907",
    "COMMUTATION,908",
    "RADIO-TRANSMISSION,909",
    "METEOROLOGIE,910",
    "AVIATION CIVILE,911",
    "PETRO-CHIMIE,914",
    "MECANIQUE AUTOMOBILE,915",
    "CONSTRUCTION METALLIQUE,916",
    "MENUISERIE EBENISTERIE,917",
    "MINE ET GEOLOGIE,918",
    "METALLURGIE,919",
    "DESSIN DE BATIMENT,920",
    "INSTALLATION SANITAIRE,921",
    "TOLERIE,922",
    "AJUSTAGE ET SOUDURE,923",
  ];
  //
  int a = 0;
  int s = 0;
  int b = 0;
  int p = 0;
  int dd = 0;
  //
  int option = 0;
  int p_e = 0;
  int p_o = 0;
  //
  List<Map<String, dynamic>> listeDistrict2 = [
    {"p": "BAS-UELE", "d": "BAS-UELE"},
    {"p": "EQUATEUR", "d": "EQUATEUR 1"},
    {"p": "EQUATEUR", "d": "EQUATEUR 2"},
    {"p": "HAUT-KATANGA", "d": "HAUT-KATANGA 1"},
    {"p": "HAUT-KATANGA", "d": "HAUT-KATANGA 2"},
    {"p": "HAUT-LOMAMI", "d": "HAUT-LOMAMI 1"},
    {"p": "HAUT-LOMAMI", "d": "HAUT-LOMAMI 2"},
    {"p": "HAUT-UELE", "d": "HAUT-UELE 1"},
    {"p": "HAUT-UELE", "d": "HAUT-UELE 2"},
    {"p": "ITURI", "d": "ITURI 1"},
    {"p": "ITURI", "d": "ITURI 2"},
    {"p": "ITURI", "d": "ITURI 3"},
    {"p": "KASAI", "d": "KASAI 1"},
    {"p": "KASAI", "d": "KASAI 2"},
    {"p": "KASAI CENTRAL", "d": "KASAI CENTRAL 1"},
    {"p": "KASAI CENTRAL", "d": "KASAI CENTRAL 2"},
    {"p": "KASAI ORIENTAL", "d": "KASAI ORIENTAL 1"},
    {"p": "KASAI ORIENTAL", "d": "KASAI ORIENTAL 2"},
    {"p": "KINSHASA", "d": "KINSHASA-FUNA"},
    {"p": "KINSHASA", "d": "KINSHASA-LUKUNGA"},
    {"p": "KINSHASA", "d": "KINSHASA-MONT AMBA"},
    {"p": "KINSHASA", "d": "KINSHASA-PLATEAU"},
    {"p": "KINSHASA", "d": "KINSHASA-TSHANGU"},
    {"p": "KONGO CENTRAL", "d": "KONGO CENTRAL 1"},
    {"p": "KONGO CENTRAL", "d": "KONGO CENTRAL 2"},
    {"p": "KONGO CENTRAL", "d": "KONGO CENTRAL 3"},
    {"p": "KWANGO", "d": "KWANGO 1"},
    {"p": "KWANGO", "d": "KWANGO 2"},
    {"p": "KWILU", "d": "KWILU 1"},
    {"p": "KWILU", "d": "KWILU 2"},
    {"p": "KWILU", "d": "KWILU 3"},
    {"p": "LOMAMI", "d": "LOMAMI"},
    {"p": "LOMAMI", "d": "LOMAMI 2"},
    {"p": "LUALABA", "d": "LUALABA 1"},
    {"p": "LUALABA", "d": "LUALABA 2"},
    {"p": "MAI-NDOMBE", "d": "MAI-NDOMBE 1"},
    {"p": "MAI-NDOMBE", "d": "MAI-NDOMBE 2"},
    {"p": "MAI-NDOMBE", "d": "MAI-NDOMBE 3"},
    {"p": "MANIEMA", "d": "MANIEMA 1"},
    {"p": "MANIEMA", "d": "MANIEMA 2"},
    {"p": "MONGALA", "d": "MONGALA 1"},
    {"p": "MONGALA", "d": "MONGALA 2"},
    {"p": "NORD-KIVU", "d": "NORD-KIVU 1"},
    {"p": "NORD-KIVU", "d": "NORD-KIVU 2"},
    {"p": "NORD-KIVU", "d": "NORD-KIVU 3"},
    {"p": "NORD-UBANGI", "d": "NORD-UBANGI 1"},
    {"p": "NORD-UBANGI", "d": "NORD-UBANGI 2"},
    {"p": "SANKURU", "d": "SANKURU 1"},
    {"p": "SANKURU", "d": "SANKURU 2"},
    {"p": "SUD-KIVU", "d": "SUD-KIVU 2"},
    {"p": "SUD-KIVU", "d": "SUD-KIVU 1"},
    {"p": "SUD-KIVU", "d": "SUD-KIVU 3"},
    {"p": "SUD-UBANGI", "d": "SUD-UBANGI 1"},
    {"p": "SUD-UBANGI", "d": "SUD-UBANGI 2"},
    {"p": "TANGANYIKA", "d": "TANGANYIKA 1"},
    {"p": "TANGANYIKA", "d": "TANGANYIKA 2"},
    {"p": "TSHOPO", "d": "TSHOPO 1"},
    {"p": "TSHOPO", "d": "TSHOPO 2"},
    {"p": "TSHUAPA", "d": "TSHUAPA 1"},
    {"p": "TSHUAPA", "d": "TSHUAPA 2"}
  ];
  //
  List<String> listeDistrict = [];
  //
  RxInt type = 0.obs;
  List listeProvince = [
    "Bas-Uele",
    "Equateur",
    "Haut-Katanga",
    "Haut-Lomami",
    "Haut-Uele",
    "Ituri",
    "Kasai",
    "Kasai central",
    "Kasai oriental",
    "Kinshasa",
    "Kongo Central",
    "Kwango",
    "Kwilu",
    "Lomami",
    "Lualaba",
    "Mai-Ndombe",
    "Maniema",
    "Mongala",
    "Nord-Kivu",
    "Nord-Ubangi",
    "Sankuru",
    "Sud-Kivu",
    "Sud-Ubangi",
    "Tanganyika",
    "Tshopo",
    "Tshuapa",
  ];
  int pp = 9;
  //
  String ext1 = "png";
  RxInt i = 0.obs;
  XFile? img1;
  //
  DateTime? d;
  bool _showPaymentNotice = true;
  bool _isPaymentNoticeExpanded = true;

  //
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    //

    listeDistrict.clear();
    //
    for (var element in listeDistrict2) {
      if ("${element['p']}".toLowerCase() ==
          ("${listeProvince[0]}".toLowerCase())) {
        listeDistrict.add("${element['d']}");
      }
    }
    _chargerTarifsDocuments();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.only(
          left: 12,
          right: 12,
          top: 16,
          bottom: 30,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const DemandeBanniere(
              titre: "Demande de document",
              sousTitre:
                  "Remplissez le formulaire ci-dessous. Les champs marqués « optionnel » ne sont pas obligatoires.",
              icon: Icons.description_outlined,
            ),
            const SizedBox(height: 16),
            const DemandeTitreSection(
              titre: "Type de document",
              icon: Icons.category_outlined,
            ),
            const SizedBox(height: 10),
            Obx(
              () => dropdownDemande<int>(
                label: "Type de document",
                icon: Icons.description_outlined,
                value: type.value,
                items: List.generate(
                  types.length,
                  (index) => DropdownMenuItem<int>(
                    value: index,
                    child: Text(
                      types[index],
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                onChanged: (value) {
                  if (value != null) {
                    type.value = value;
                  }
                },
              ),
            ),
            const SizedBox(height: 12),
            if (_showPaymentNotice) ...[
              Obx(
                () => PaymentNoticeBanner(
                  isTransactionOnly: _estDocumentNonPayant(type.value),
                  expanded: _isPaymentNoticeExpanded,
                  onToggle: () {
                    setState(() {
                      _isPaymentNoticeExpanded = !_isPaymentNoticeExpanded;
                    });
                  },
                  onClose: () {
                    setState(() {
                      _showPaymentNotice = false;
                    });
                  },
                ),
              ),
              const SizedBox(height: 16),
            ],
            const DemandeTitreSection(
              titre: "Identité de l'élève propriétaire",
              icon: Icons.person_outline,
            ),
            const SizedBox(height: 10),
            champDemande(nom, "Nom", Icons.person),
            const SizedBox(height: 10),
            champDemande(postnom, "Post-nom", Icons.person_outline),
            const SizedBox(height: 10),
            champDemande(prenom, "Prénom", Icons.badge_outlined),
            const SizedBox(height: 12),
            choixDemande(
              label: "Genre",
              valeurs: genres.map((element) => "$element").toList(),
              selection: "${genres[genre]}",
              onSelected: (valeur) {
                setState(() {
                  final index = genres
                      .indexWhere((element) => "$element" == valeur);
                  genre = index < 0 ? 0 : index;
                });
              },
            ),
            const SizedBox(height: 12),
            champDemande(
              lieu_de_naissance,
              "Lieu de naissance",
              Icons.place_outlined,
            ),
            const SizedBox(height: 10),
            champSelectionDemande(
              label: "Date de naissance",
              icon: Icons.calendar_today_outlined,
              value: d == null ? null : "${d!.day}/${d!.month}/${d!.year}",
              hint: "Sélectionner une date",
              onTap: () {
                showDatePicker(
                  context: context,
                  initialDate: d ?? DateTime.now(),
                  firstDate: DateTime(1900),
                  lastDate: DateTime(2090),
                ).then((value) {
                  if (value != null && mounted) {
                    setState(() {
                      d = value;
                    });
                  }
                });
              },
            ),
            const SizedBox(height: 10),
            champDemande(nom_pere, "Nom du père", Icons.person),
            const SizedBox(height: 10),
            champDemande(nom_mere, "Nom de la mère", Icons.person_outline),
            const SizedBox(height: 10),
            dropdownDemande<int>(
              label: "Province d'origine",
              icon: Icons.map_outlined,
              value: p,
              items: List.generate(
                listeProvince.length,
                (index) => DropdownMenuItem<int>(
                  value: index,
                  child: Text(
                    listeProvince[index],
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              onChanged: (value) {
                if (value == null) return;
                setState(() {
                  p = value;
                  p_o = value;
                });
              },
            ),
            const SizedBox(height: 10),
            champDemande(
              telephone,
              "Numéro de téléphone",
              Icons.phone,
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 10),
            champDemande(adresse, "Adresse", Icons.home_outlined),
            const SizedBox(height: 16),
            const DemandeTitreSection(
              titre: "Déposant de la demande",
              icon: Icons.person_search_outlined,
            ),
            const SizedBox(height: 10),
            choixDemande(
              label: "Qui dépose la demande ?",
              valeurs: const ["Pour moi-même", "En assistance"],
              selection: demandeurMode,
              onSelected: (valeur) {
                setState(() => demandeurMode = valeur);
              },
            ),
            if (demandeurMode == "En assistance") ...[
              const SizedBox(height: 12),
              champDemande(
                assistantNom,
                "Nom de l'assistant",
                Icons.person,
              ),
              const SizedBox(height: 10),
              champDemande(
                assistantPostnom,
                "Post-nom de l'assistant",
                Icons.person_outline,
              ),
              const SizedBox(height: 10),
              champDemande(
                assistantPrenom,
                "Prénom de l'assistant",
                Icons.badge_outlined,
              ),
              const SizedBox(height: 10),
              champDemande(
                assistantTelephone,
                "Numéro de téléphone de l'assistant",
                Icons.phone,
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 10),
              dropdownDemande<String>(
                label: "Affinité",
                icon: Icons.people_outline,
                value: affiniteAssistant,
                items: affinitesAssistant
                    .map((valeur) => DropdownMenuItem<String>(
                          value: valeur,
                          child: Text(valeur),
                        ))
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => affiniteAssistant = value);
                  }
                },
              ),
            ],
            if (demandeurMode == "En assistance") ...[
              const SizedBox(height: 12),
              ProcurationSection(
                procuration: procuration,
                onChoisirPhoto: () async {
                  final choix = await choisirPhotoProcuration(context);
                  if (choix != null && mounted) {
                    setState(() => procuration = choix);
                  }
                },
                onChoisirPdf: () async {
                  final choix = await choisirPdfProcuration();
                  if (choix != null && mounted) {
                    setState(() => procuration = choix);
                  }
                },
                onRetirer: () => setState(() => procuration = null),
              ),
            ],
            const SizedBox(height: 16),
            const DemandeTitreSection(
              titre: "Photo de l'élève",
              icon: Icons.photo_camera_outlined,
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: boutonSecondaireDemande(
                    label: "Joindre la photo",
                    icon: Icons.file_present,
                    onPressed: () async {
                      final ImagePicker picker = ImagePicker();
                      final XFile? choix = await picker.pickImage(
                        source: ImageSource.gallery,
                      );
                      if (choix == null) return;
                      img1 = choix;
                      ext1 = img1!.name.split(".").last;
                      i.value = 1;
                      if (mounted) setState(() {});
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: boutonSecondaireDemande(
                    label: "Prendre une photo",
                    icon: Icons.photo_library,
                    onPressed: () async {
                      final ImagePicker picker = ImagePicker();
                      final XFile? choix = await picker.pickImage(
                        source: ImageSource.camera,
                        imageQuality: 75,
                        maxWidth: 500,
                        maxHeight: 500,
                      );
                      if (choix == null) return;
                      img1 = choix;
                      ext1 = img1!.name.split(".").last;
                      i.value = 1;
                      if (mounted) setState(() {});
                    },
                  ),
                ),
              ],
            ),
            Obx(() {
              if (i.value == 0 || img1 == null) {
                return const SizedBox.shrink();
              }
              return Container(
                height: 220,
                width: double.infinity,
                margin: const EdgeInsets.only(top: 12),
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: Image.file(
                  File(img1!.path),
                  fit: BoxFit.cover,
                ),
              );
            }),
            const SizedBox(height: 16),
            const DemandeTitreSection(
              titre: "Information liée à l'école",
              icon: Icons.school_outlined,
            ),
            const SizedBox(height: 10),
            Obx(() {
              final nomEcole = "${ecole.value["ecole"] ?? ''}".trim();
              final provinceEcole = "${ecole.value["province"] ?? ''}".trim();
              final valeur = nomEcole.isEmpty
                  ? null
                  : "$nomEcole${provinceEcole.isEmpty ? '' : ' / $provinceEcole'}";
              return champSelectionDemande(
                label: "École",
                icon: Icons.school_outlined,
                value: valeur,
                hint: "Sélectionner une école",
                onTap: () {
                  showSearch(context: context, delegate: RechercheEcole());
                },
              );
            }),
            const SizedBox(height: 10),
            dropdownDemande<int>(
              label: "Province",
              icon: Icons.map_outlined,
              value: p_e,
              items: List.generate(
                listeProvince.length,
                (index) => DropdownMenuItem<int>(
                  value: index,
                  child: Text(
                    listeProvince[index],
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              onChanged: (value) {
                if (value == null) return;
                setState(() {
                  p_e = value;
                  listeDistrict.clear();
                  for (var element in listeDistrict2) {
                    if ("${element['p']}".toLowerCase() ==
                        ("${listeProvince[p_e]}".toLowerCase())) {
                      listeDistrict.add("${element['d']}");
                    }
                  }
                  dd = 0;
                });
              },
            ),
            const SizedBox(height: 10),
            dropdownDemande<int>(
              label: "Province éducationnelle",
              icon: Icons.account_balance_outlined,
              value: dd < listeDistrict.length ? dd : 0,
              items: List.generate(
                listeDistrict.length,
                (index) => DropdownMenuItem<int>(
                  value: index,
                  child: Text(
                    listeDistrict[index],
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    dd = value;
                  });
                }
              },
            ),
            const SizedBox(height: 10),
            dropdownDemande<int>(
              label: "Option",
              icon: Icons.menu_book_outlined,
              value: option,
              items: List.generate(
                listeOptions.length,
                (index) => DropdownMenuItem<int>(
                  value: index,
                  child: Text(
                    "${listeOptions[index]}".split(",")[0],
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    option = value;
                  });
                }
              },
            ),
            const SizedBox(height: 10),
            Obx(
              () => champSelectionDemande(
                label: "Année scolaire",
                icon: Icons.calendar_month_outlined,
                value: annee.value.isEmpty ? null : annee.value,
                hint: "Sélectionner une année",
                onTap: () {
                  showSearch(context: context, delegate: RechercheAnnee());
                },
              ),
            ),
            const SizedBox(height: 20),
            boutonPrincipalDemande(
              label: "Envoyer la demande",
              icon: Icons.send,
              onPressed: () async {
                if (nom.text.isEmpty) {
                  messageErreur("Erreur", "Veuillez remplire le champ nom");
                } else if (postnom.text.isEmpty) {
                  messageErreur("Erreur", "Veuillez remplire le champ postnom");
                } else if (prenom.text.isEmpty) {
                  messageErreur("Erreur", "Veuillez remplire le champ prenom");
                } else if (lieu_de_naissance.text.isEmpty) {
                  messageErreur(
                    "Erreur",
                    "Veuillez remplire le champ lieu de naissance",
                  );
                } else if (d == null) {
                  messageErreur(
                    "Erreur",
                    "Veuillez indiquer une date de naissance",
                  );
                } else if (nom_pere.text.isEmpty) {
                  messageErreur(
                    "Erreur",
                    "Veuillez remplire le champ nom du père",
                  );
                } else if (nom_mere.text.isEmpty) {
                  messageErreur(
                    "Erreur",
                    "Veuillez remplire le champ nom mère",
                  );
                } else if (telephone.text.isEmpty) {
                  messageErreur(
                    "Erreur",
                    "Veuillez entrer un numéro de téléphone",
                  );
                } else if (adresse.text.isEmpty) {
                  messageErreur("Erreur", "Veuillez entrer une adresse");
                } else if (demandeurMode == null || demandeurMode!.isEmpty) {
                  messageErreur(
                    "Erreur",
                    "Veuillez préciser qui dépose la demande",
                  );
                } else if (demandeurMode == "En assistance" &&
                    (assistantNom.text.trim().isEmpty ||
                        assistantPostnom.text.trim().isEmpty ||
                        assistantPrenom.text.trim().isEmpty ||
                        assistantTelephone.text.trim().isEmpty)) {
                  messageErreur(
                    "Erreur",
                    "Veuillez renseigner le nom, post-nom, prénom et téléphone de l'assistant",
                  );
                } else if (demandeurMode == "En assistance" &&
                    procuration == null) {
                  messageErreur(
                    "Erreur",
                    "Veuillez joindre une procuration (photo ou PDF) pour une demande déposée par un tiers",
                  );
                } else if (ecole.value["ecole"] == null ||
                    "${ecole.value["ecole"]}".trim().isEmpty) {
                  messageErreur("Erreur", "Veuillez selectionner une école");
                } else if (annee.value.isEmpty) {
                  messageErreur(
                    "Erreur",
                    "Veuillez selectionner une période (année)",
                  );
                } else if (img1 == null) {
                  messageErreur("Erreur", "Veuillez selectionner une photo");
                } else {
                  var connectivityResult =
                      await (Connectivity().checkConnectivity());
                  if (connectivityResult
                          .contains(ConnectivityResult.mobile) ||
                      connectivityResult.contains(ConnectivityResult.wifi)) {
                    Get.dialog(
                      Center(
                        child: Container(
                          height: 40,
                          width: 40,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const CircularProgressIndicator(
                            strokeWidth: 7,
                          ),
                        ),
                      ),
                    );
                    DateTime d2 = DateTime.now();
                    Uint8List l1 = await img1!.readAsBytes();
                    String vd = d!.day < 9 ? "0${d!.day}" : "${d!.day}";
                    String vm = d!.month < 9 ? "0${d!.month}" : "${d!.month}";
                    String ddd = "${d!.year}-$vm-$vd";
                    Map<String, dynamic> formulaireD = {
                      "nom": nom.text,
                      "postnom": postnom.text,
                      "prenom": prenom.text,
                      "sexe": genres[genre],
                      "nompere": nom_pere.text,
                      "nommere": nom_mere.text,
                      "telephone": telephone.text,
                      "adresse": adresse.text,
                      "provinceOrigine": listeProvince[p_o],
                      "lieuNaissance": lieu_de_naissance.text,
                      "dateNaissance": ddd,
                      "photo": l1,
                      "ext1": ext1,
                      "ecole": ecole.value["ecole"],
                      "provinceEcole": listeProvince[p_e],
                      "provinceEducationnel": listeDistrict[dd],
                      "option": "${listeOptions[option]}".split(",")[1],
                      "annee": annee.value,
                      "datedemande": "${d2.day}/${d2.month}/${d2.year}",
                      "documenrDemandecode": type.value,
                      "documenrDemande": "${types[type.value]}",
                      "valider": 0,
                      "type": 1,
                      "matricule": "",
                      "demandeurType": demandeurMode == "En assistance"
                          ? "assiste"
                          : "lui_meme",
                      "assistantNom": demandeurMode == "En assistance"
                          ? assistantNom.text.trim()
                          : "",
                      "assistantPostnom": demandeurMode == "En assistance"
                          ? assistantPostnom.text.trim()
                          : "",
                      "assistantPrenom": demandeurMode == "En assistance"
                          ? assistantPrenom.text.trim()
                          : "",
                      "assistantTelephone": demandeurMode == "En assistance"
                          ? assistantTelephone.text.trim()
                          : "",
                      "assistantAffinite": demandeurMode == "En assistance"
                          ? affiniteAssistant
                          : "",
                      "procuration": demandeurMode == "En assistance"
                          ? procuration?.bytes
                          : null,
                      "procurationExt": demandeurMode == "En assistance"
                          ? (procuration?.ext ?? "")
                          : "",
                      "procurationNom": demandeurMode == "En assistance"
                          ? (procuration?.nom ?? "")
                          : "",
                    };
                    final double prix = _prixTotalDocument(type.value);
                    showDialog(
                      context: context,
                      builder: (c) {
                        return Material(
                          color: Colors.transparent,
                          child: Center(
                            child: Container(
                              padding: const EdgeInsets.all(15),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              height: 300,
                              width: 270,
                              child: PayementMethode(
                                formulaireD,
                                prix,
                                send,
                                types[type.value],
                                "document",
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  }
                }
              },
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  send(Map formulaireD) async {
    //Get.back();
    print("J'envoi ici");
    DemandeDocumentController demandeDocumentController = Get.find();
    //ByteArrayInputStream//formulaireD
    //
    Timer(const Duration(seconds: 1), () {
      demandeDocumentController.faireUneDemande(formulaireD);
    });
  }

  String getCode() {
    String n = "";
    var rng = Random();
    for (var i = 0; i < 17; i++) {
      n = "$n${rng.nextInt(9)}";
    }
    return n;
  }

  messageErreur(String titre, String message) {
    //GetSnackBar(title: titre, message: message);
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(titre),
          content: Text(message),
          actions: [
            IconButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              icon: const Icon(
                Icons.close,
              ),
            )
          ],
        );
      },
    );
  }

  String getReference() {
    var uuid = const Uuid();
    return uuid.v4();
  }

  Future<void> _createFolderAndSave(
      String folderName, List<Map<String, dynamic>> liste) async {
    try {
      //
      Directory appDocDir = await getApplicationDocumentsDirectory();
      String appDocPath = appDocDir.path;
      //final folderName = "some_name";
      final path = Directory("$appDocPath/$folderName");
      if ((await path.exists())) {
        // TODO:
        print("exist");
      } else {
        path.create();
        for (int t = 0; t < liste.length; t++) {
          //
          File("${path.create()}/t.${liste[t]['type']}")
              .create(recursive: true)
              .then((File file) {
            //
            file.writeAsBytes(liste[t]["data"]); //
          });
        }
        //print("not exist");
      }
    } catch (e) {
      print("_______________: $e");
    }
  }

  //
}


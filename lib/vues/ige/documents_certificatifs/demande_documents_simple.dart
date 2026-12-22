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

class DemandeDocumentsSimple extends StatefulWidget {
  String? titre;
  //
  DemandeDocumentsSimple(this.titre, {Key? key}) : super(key: key);
  //
  @override
  State<StatefulWidget> createState() {
    return _DemandeDocument();
  }
}

class _DemandeDocument extends State<DemandeDocumentsSimple> {
  List types = [
    "Attestation d'équivalence",
    "Attestation de non délivrance de diplôme",
    "Attestation reussite (EXETAT)",
    "Brevet de spécialisation professionnelle et pédagogique",
    "Brevet professionnel",
    "Certificat d'aptitude professionnelle en enseignement",
    "Certificat de réussite à l'examen d'état",
    "Diplôme d'aptitude professionnelle",
    "Diplôme d'etat",
  ];
  RxInt type = 0.obs;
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
  String ext1 = "png";
  RxInt i = 0.obs;
  XFile? img1;
  //
  DateTime? d;
  //
  TextEditingController code = TextEditingController();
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
  bool _showPaymentNotice = true;
  bool _isPaymentNoticeExpanded = true;
  //
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    //

    listeDistrict.clear();
    _chargerTarifsDocuments();
    //
  }

  Future<void> _chargerTarifsDocuments() async {
    final tarifs = await Connexion.getTarifsDocuments();
    if (!mounted || tarifs.isEmpty) return;
    setState(() => tarifsDocuments = tarifs);
  }

  double _prixDocument(int index) {
    if (index >= 0 && index < types.length) {
      final tarif = tarifsDocuments["${types[index]}"];
      if (tarif != null) return tarif;
    }
    final estNonPayant =
        types[index] == "Performance par épreuve et par établissement";
    return estNonPayant ? 1.0 : 8.0;
  }

  //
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
              PaymentNoticeBanner(
                isTransactionOnly: false,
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
              const SizedBox(height: 16),
            ],
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFFF3F7F5),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Image.asset(
                "assets/logo_min_edu_nc.png",
                height: 110,
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(height: 16),
            const DemandeTitreSection(
              titre: "Information liée au document",
              icon: Icons.article_outlined,
            ),
            const SizedBox(height: 10),
            champDemande(
              code,
              "Code ou matricule",
              Icons.badge_outlined,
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
            const SizedBox(height: 20),
            boutonPrincipalDemande(
              label: "Envoyer la demande",
              icon: Icons.send,
              onPressed: () async {
                if (demandeurMode == null || demandeurMode!.isEmpty) {
                  messageErreur(
                    "Erreur",
                    "Veuillez préciser qui dépose la demande",
                  );
                  return;
                }
                if (demandeurMode == "En assistance" &&
                    (assistantNom.text.trim().isEmpty ||
                        assistantPostnom.text.trim().isEmpty ||
                        assistantPrenom.text.trim().isEmpty ||
                        assistantTelephone.text.trim().isEmpty)) {
                  messageErreur(
                    "Erreur",
                    "Veuillez renseigner le nom, post-nom, prénom et téléphone de l'assistant",
                  );
                  return;
                }
                if (demandeurMode == "En assistance" && procuration == null) {
                  messageErreur(
                    "Erreur",
                    "Veuillez joindre une procuration (photo ou PDF) pour une demande déposée par un tiers",
                  );
                  return;
                }
                var connectivityResult =
                    await (Connectivity().checkConnectivity());
                if (connectivityResult
                        .contains(ConnectivityResult.mobile) ||
                    connectivityResult.contains(ConnectivityResult.wifi)) {
                  DateTime d2 = DateTime.now();
                  Map<String, dynamic> formulaireD = {
                    "annee": annee.value,
                    "dateDemande": "${d2.day}/${d2.month}/${d2.year}",
                    "status": 0,
                    "documenrDemandecode": type.value,
                    "documenrDemande": types[type.value],
                    "codePaiement": "",
                    "matricule": code.text,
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
                  final double prix = _prixDocument(type.value);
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
      demandeDocumentController.faireUneDemandeDiplome(formulaireD);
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

import 'dart:io';
import 'dart:typed_data';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:epst_app/models/historiquedb.dart';
import 'package:epst_app/utils/connexion.dart';
import 'package:epst_app/utils/depotcontroler.dart';
import 'package:epst_app/vues/reference.dart';
import 'package:epst_app/vues/plainte/transsfere.dart';
import 'package:get/get.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get_storage/get_storage.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

import 'plainte_historique.dart';

class DepotPlainte extends StatefulWidget {
  String? titre;

  DepotPlainte({Key? key, this.titre}) : super(key: key);

  @override
  State<StatefulWidget> createState() {
    return _DepotPlainte();
  }
}

class _DepotPlainte extends State<DepotPlainte> {
  bool exp = false;
  final TextEditingController nomC = TextEditingController();
  final TextEditingController postnomC = TextEditingController();
  final TextEditingController prenomC = TextEditingController();
  final TextEditingController telephoneC = TextEditingController();
  final TextEditingController emailC = TextEditingController();
  final TextEditingController etablissementC = TextEditingController();
  final TextEditingController messageC = TextEditingController();
  final TextEditingController assistantNomC = TextEditingController();
  final TextEditingController assistantPostnomC = TextEditingController();
  final TextEditingController assistantPrenomC = TextEditingController();
  final TextEditingController assistantTelephoneC = TextEditingController();

  // Profil / sexe
  String? sexe;
  String? profil;
  String? demandeurMode = "Pour moi-même";
  String affiniteAssistant = "Parents";
  final List<String> affinitesAssistant = [
    "Parents",
    "Amis",
    "Collègue",
    "Voisin",
    "Connaissance",
    "Autre",
  ];

  // Géolocalisation
  Position? position;
  bool chargementPosition = false;

  final List<String> listeSexe = ["Masculin", "Féminin"];
  final List<String> listeProfil = [
    "Lui-même victime",
    "Assistant victime",
  ];

  int a = 0;
  int p = 0;
  int pe = 0;
  var Fichier = "";
  List listeProvince = [
    "Bas-Uele",
    "Equateur",
    "Haut-Katanga",
    "Haut-Lomami",
    "Haut-Uele",
    "Ituri",
    "Kasaï",
    "Kasaï central",
    "Kasaï oriental",
    "Kinshasa",
    "Kongo-Central",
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

  // Provinces éducationnelles liées à chaque province administrative.
  final Map<String, List<String>> provincesEducation = {
    "Bas-Uele": ["Bas-Uele"],
    "Equateur": ["Equateur 1", "Equateur 2"],
    "Haut-Katanga": ["Haut-Katanga 1", "Haut-Katanga 2"],
    "Haut-Lomami": ["Haut-Lomami 1", "Haut-Lomami 2"],
    "Haut-Uele": ["Haut-Uele 1", "Haut-Uele 2"],
    "Ituri": ["Ituri 1", "Ituri 2", "Ituri 3"],
    "Kasaï": ["Kasaï 1", "Kasaï 2"],
    "Kasaï central": ["Kasaï-Central 1", "Kasaï-Central 2"],
    "Kasaï oriental": ["Kasaï-Oriental 1", "Kasaï-Oriental 2"],
    "Kinshasa": [
      "Kinshasa Tshangu",
      "Kinshasa Lukunga",
      "Kinshasa Funa",
      "Kinshasa Mont-Amba",
      "Kinshasa Plateau",
    ],
    "Kongo-Central": [
      "Kongo Central 1",
      "Kongo Central 2",
      "Kongo Central 3",
    ],
    "Kwango": ["Kwango 1", "Kwango 2"],
    "Kwilu": ["Kwilu 1", "Kwilu 2", "Kwilu 3"],
    "Lomami": ["Lomami 1", "Lomami 2"],
    "Lualaba": ["Lualaba 1", "Lualaba 2"],
    "Mai-Ndombe": ["Mai-Ndombe 1", "Mai-Ndombe 2", "Mai-Ndombe 3"],
    "Maniema": ["Maniema 1", "Maniema 2"],
    "Mongala": ["Mongala 1", "Mongala 2"],
    "Nord-Kivu": ["Nord-Kivu 1", "Nord-Kivu 2", "Nord-Kivu 3"],
    "Nord-Ubangi": ["Nord-Ubangi 1", "Nord-Ubangi 2"],
    "Sankuru": ["Sankuru 1", "Sankuru 2"],
    "Sud-Kivu": ["Sud-Kivu 1", "Sud-Kivu 2", "Sud-Kivu 3"],
    "Sud-Ubangi": ["Sud-Ubangi 1", "Sud-Ubangi 2"],
    "Tanganyika": ["Tanganyika 1", "Tanganyika 2"],
    "Tshopo": ["Tshopo 1", "Tshopo 2"],
    "Tshuapa": ["Tshuapa 1", "Tshuapa 2"],
  };

  List<String> get listeProvinceEducation =>
      provincesEducation[listeProvince[p]] ?? const [];

  //
  int ti = 0;
  //
  List listeFichierSave = [];
  //
  List<String> listeTiquet = [
    "Gratuité de l'enseignement",
    "Violences basées sur le genre",
    "Diplôme d'état",
    "Examen d'état",
    "TENAFEP",
    "TENASOP",
    "Mesure disciplinaire",
    "Suspension",
    "Salaire ou prime",
    "Corruption",
    "Matricule",
    "Autres...",
  ];
  //
  DepotController depotController = Get.find();
  //
  final Color _primaire = const Color(0xFF0D47A1);

  @override
  void initState() {
    super.initState();
    _chargerThematiques();
  }

  Future<void> _chargerThematiques() async {
    final themes = await Connexion.getThematiquesPlainte();
    if (!mounted || themes.isEmpty) return;
    setState(() {
      listeTiquet = themes;
      if (a >= listeTiquet.length) a = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(widget.titre ?? "MGP"),
        actions: [
          PopupMenuButton(
            icon: const Icon(Icons.menu),
            onSelected: (e) {
              //
              if (e == 1) {
                Get.to(const PlainteHis());
              } else {
                Get.to(const References());
              }
            },
            itemBuilder: (context) {
              return [
                const PopupMenuItem(
                  value: 1,
                  child: Text("Historique"),
                ),
                const PopupMenuItem(
                  value: 2,
                  child: Text("Reference"),
                ),
              ];
            },
          ),
          const Padding(padding: EdgeInsets.only(right: 10))
        ],
      ),
      body: SingleChildScrollView(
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
              _banniere(),
              const SizedBox(height: 16),
              _titreSection("Identité du plaignant", Icons.person_outline),
              const SizedBox(height: 10),
              _champ(nomC, "Nom", Icons.person),
              const SizedBox(height: 10),
              _champ(postnomC, "Post-nom", Icons.person_outline),
              const SizedBox(height: 10),
              _champ(prenomC, "Prénom", Icons.badge_outlined),
              const SizedBox(height: 12),
              _choix(
                label: "Sexe",
                valeurs: listeSexe,
                selection: sexe,
                onSelected: (v) {
                  setState(() => sexe = v);
                },
              ),
              const SizedBox(height: 20),
              _titreSection("Coordonnées", Icons.contact_phone_outlined),
              const SizedBox(height: 10),
              _champ(
                telephoneC,
                "Téléphone",
                Icons.phone,
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 10),
              _champ(
                emailC,
                "Email (optionnel)",
                Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 10),
              _champ(
                etablissementC,
                "Établissement (école, ministère, etc.) - optionnel",
                Icons.school_outlined,
              ),
              const SizedBox(height: 12),
              _choix(
                label: "Profil du plaignant",
                valeurs: listeProfil,
                selection: profil,
                onSelected: (v) {
                  setState(() => profil = v);
                },
              ),
              const SizedBox(height: 20),
              _titreSection("Déposant de la plainte", Icons.person_search_outlined),
              const SizedBox(height: 10),
              _choix(
                label: "Qui dépose la plainte ?",
                valeurs: const ["Pour moi-même", "En assistance"],
                selection: demandeurMode,
                onSelected: (v) {
                  setState(() => demandeurMode = v);
                },
              ),
              if (demandeurMode == "En assistance") ...[
                const SizedBox(height: 12),
                _champ(assistantNomC, "Nom de l'assistant", Icons.person),
                const SizedBox(height: 10),
                _champ(
                  assistantPostnomC,
                  "Post-nom de l'assistant",
                  Icons.person_outline,
                ),
                const SizedBox(height: 10),
                _champ(
                  assistantPrenomC,
                  "Prénom de l'assistant",
                  Icons.badge_outlined,
                ),
                const SizedBox(height: 10),
                _champ(
                  assistantTelephoneC,
                  "Téléphone de l'assistant",
                  Icons.phone,
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 10),
                _dropdown<String>(
                  label: "Affinité",
                  prefix: Icons.people_outline,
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
              const SizedBox(height: 20),
              _titreSection("Localisation", Icons.location_on_outlined),
              const SizedBox(height: 10),
              _dropdown<int>(
                label: "Province",
                prefix: Icons.map_outlined,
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
                  setState(() {
                    p = value ?? 0;
                    pe = 0;
                  });
                },
              ),
              const SizedBox(height: 10),
              _dropdown<int>(
                label: "Province éducation",
                prefix: Icons.account_balance_outlined,
                value:
                    pe < listeProvinceEducation.length ? pe : 0,
                items: List.generate(
                  listeProvinceEducation.length,
                  (index) => DropdownMenuItem<int>(
                    value: index,
                    child: Text(
                      listeProvinceEducation[index],
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                onChanged: (value) {
                  setState(() {
                    pe = value ?? 0;
                  });
                },
              ),
              const SizedBox(height: 20),
              _titreSection("Géolocalisation (obligatoire)", Icons.my_location),
              const SizedBox(height: 10),
              _carteGeolocalisation(),
              const SizedBox(height: 20),
              _titreSection("Objet de la plainte", Icons.assignment_outlined),
              const SizedBox(height: 10),
              _dropdown<int>(
                label: "Thématique",
                prefix: Icons.category_outlined,
                value: a,
                items: List.generate(
                  listeTiquet.length,
                  (index) => DropdownMenuItem<int>(
                    value: index,
                    child: Text(
                      listeTiquet[index],
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                onChanged: (value) {
                  setState(() {
                    a = value ?? 0;
                  });
                },
              ),
              const SizedBox(height: 20),
              _zoneMessage(context),
              const SizedBox(height: 16),
              Obx(
                () => Column(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children:
                      List.generate(depotController.listeFichier.length, (x) {
                    return ListTile(
                      dense: true,
                      leading: const Icon(Icons.file_present),
                      title: Text("Pièce n° ${x + 1}"),
                      trailing: IconButton(
                        onPressed: () {
                          //
                          setState(() {
                            listeFichierSave.removeAt(x);
                            depotController.listeFichier.removeAt(x);
                          });
                          //
                        },
                        icon: const Icon(Icons.close),
                      ),
                    );
                  }),
                ),
              ),
              const SizedBox(height: 20),
              ListenableBuilder(
                listenable: Listenable.merge([
                  nomC,
                  postnomC,
                  prenomC,
                  telephoneC,
                  emailC,
                  messageC,
                  assistantNomC,
                  assistantPostnomC,
                  assistantPrenomC,
                  assistantTelephoneC,
                ]),
                builder: (context, _) {
                  final valide = _formulaireValide;
                  return ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _primaire,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: Colors.grey.shade300,
                      disabledForegroundColor: Colors.grey.shade600,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onPressed: valide ? () => _envoyer(context) : null,
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.send),
                        SizedBox(width: 8),
                        Text(
                          "Envoyer la plainte",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  //============================================================
  // Widgets du formulaire
  //============================================================

  Widget _banniere() {
    return Card(
      elevation: 0,
      color: _primaire.withOpacity(0.06),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: _primaire.withOpacity(0.25)),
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
                color: _primaire,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.report_problem_outlined,
                color: Colors.white,
              ),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Mécanisme de Gestion des Plaintes",
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 3),
                  Text(
                    "Remplissez le formulaire ci-dessous. Les champs marqués "
                    "« optionnel » ne sont pas obligatoires.",
                    style: TextStyle(fontSize: 12, color: Colors.black54),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _titreSection(String titre, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 20, color: _primaire),
        const SizedBox(width: 8),
        Text(
          titre,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: _primaire,
          ),
        ),
      ],
    );
  }

  InputDecoration _decoration(String label, IconData icon) {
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
        borderSide: BorderSide(color: _primaire, width: 1.4),
      ),
    );
  }

  Widget _champ(
    TextEditingController controller,
    String label,
    IconData icon, {
    TextInputType? keyboardType,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: _decoration(label, icon),
    );
  }

  Widget _choix({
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
          children: List.generate(valeurs.length, (index) {
            final valeur = valeurs[index];
            final actif = selection == valeur;
            return ChoiceChip(
              label: Text(valeur),
              selected: actif,
              selectedColor: _primaire.withOpacity(0.15),
              labelStyle: TextStyle(
                color: actif ? _primaire : Colors.black87,
                fontWeight: actif ? FontWeight.bold : FontWeight.normal,
              ),
              onSelected: (_) => onSelected(valeur),
            );
          }),
        ),
      ],
    );
  }

  Widget _dropdown<T>({
    required String label,
    required IconData prefix,
    required T value,
    required List<DropdownMenuItem<T>> items,
    required ValueChanged<T?> onChanged,
  }) {
    return DropdownButtonFormField<T>(
      value: value,
      isExpanded: true,
      decoration: _decoration(label, prefix),
      onChanged: onChanged,
      items: items,
    );
  }

  Widget _zoneMessage(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: Colors.grey.shade300),
      ),
      child: SizedBox(
        height: MediaQuery.of(context).size.height / 3,
        child: Column(
          children: [
            Expanded(
              flex: 8,
              child: TextField(
                controller: messageC,
                maxLines: null,
                expands: false,
                minLines: 5,
                textAlignVertical: TextAlignVertical.top,
                decoration: const InputDecoration(
                  labelText: "Message",
                  alignLabelWithHint: true,
                  prefixIcon: Padding(
                    padding: EdgeInsets.only(bottom: 60),
                    child: Icon(Icons.message_outlined, size: 20),
                  ),
                  contentPadding: EdgeInsets.all(12),
                  border: InputBorder.none,
                ),
              ),
            ),
            const Divider(height: 1),
            Expanded(
              flex: 3,
              child: Container(
                height: 50,
                padding: const EdgeInsets.only(right: 10),
                alignment: Alignment.centerRight,
                decoration: const BoxDecoration(
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(10),
                    bottomRight: Radius.circular(10),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Expanded(
                      flex: 7,
                      child: Container(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          Fichier,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                    InkWell(
                      onTap: () async {
                        await _choisirFichier();
                      },
                      child: Container(
                        height: 40,
                        width: 200,
                        alignment: Alignment.center,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Text(
                              "Joindre un document",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.blue.shade900,
                              ),
                            ),
                            const Icon(Icons.attach_file),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _carteGeolocalisation() {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: Colors.grey.shade300),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.place_outlined, color: _primaire, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    position == null
                        ? "Aucune position enregistrée"
                        : "Latitude : ${position!.latitude.toStringAsFixed(6)}\n"
                            "Longitude : ${position!.longitude.toStringAsFixed(6)}",
                    style: TextStyle(
                      fontSize: 13,
                      color: position == null
                          ? Colors.black54
                          : Colors.black87,
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: chargementPosition ? null : _demanderPosition,
                icon: chargementPosition
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Icon(
                        position == null
                            ? Icons.my_location
                            : Icons.refresh,
                        size: 20,
                      ),
                label: Text(
                  chargementPosition
                      ? "Localisation en cours..."
                      : position == null
                          ? "Obtenir ma position"
                          : "Actualiser ma position",
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              position == null
                  ? "La géolocalisation est obligatoire pour envoyer une plainte. Appuyez sur « Obtenir ma position »."
                  : "Position enregistrée. Elle est obligatoire pour envoyer la plainte.",
              style: TextStyle(
                fontSize: 11,
                color: position == null
                    ? Colors.red.shade700
                    : Colors.green.shade700,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _demanderPosition() async {
    // Accord explicite de l'utilisateur avant toute récupération.
    final accord = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Géolocalisation"),
          content: const Text(
            "Autorisez-vous l'application à récupérer votre position afin de "
            "localiser le lieu de la plainte ? Cette information est "
            "obligatoire pour envoyer la plainte.",
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text("Refuser"),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text("Autoriser"),
            ),
          ],
        );
      },
    );
    if (accord != true) return;

    setState(() => chargementPosition = true);
    try {
      bool serviceActif = await Geolocator.isLocationServiceEnabled();
      if (!serviceActif) {
        setState(() => chargementPosition = false);
        Get.snackbar("Géolocalisation",
            "Le service de localisation est désactivé sur votre appareil.");
        return;
      }
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        setState(() => chargementPosition = false);
        Get.snackbar(
            "Géolocalisation", "Permission de localisation refusée.");
        return;
      }
      final pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 20),
      );
      setState(() {
        position = pos;
        chargementPosition = false;
      });
    } catch (e) {
      setState(() => chargementPosition = false);
      Get.snackbar(
          "Géolocalisation", "Impossible d'obtenir votre position.");
    }
  }

  Future<void> _choisirFichier() async {
    await Permission.storage.request();
    //
    FilePickerResult? result =
        await FilePicker.platform.pickFiles(allowMultiple: false);
    if (result != null) {
      List<File> files =
          result.paths.map((path) => File(path!)).toList();
      files.forEach((element) async {
        List<String> extT = element.path.split(".");
        String ext = extT.last;
        String name = extT.first;
        Uint8List l = await element.readAsBytes();
        //
        listeFichierSave.add(element.path);
        //
        depotController.listeFichier.add(
          {
            "length": l.length,
            "data": l,
            "type": ext,
            "name": name,
          },
        );
      });
      setState(() {});
    }
  }

  //============================================================
  // Soumission
  //============================================================

  bool get _formulaireValide {
    final email = emailC.text.trim();
    final assistantComplet = demandeurMode != "En assistance" ||
        (assistantNomC.text.trim().isNotEmpty &&
            assistantPostnomC.text.trim().isNotEmpty &&
            assistantPrenomC.text.trim().isNotEmpty &&
            assistantTelephoneC.text.trim().isNotEmpty);
    return nomC.text.trim().isNotEmpty &&
        postnomC.text.trim().isNotEmpty &&
        prenomC.text.trim().isNotEmpty &&
        sexe != null &&
        telephoneC.text.trim().isNotEmpty &&
        (email.isEmpty || _emailValide(email)) &&
        profil != null &&
        demandeurMode != null &&
        demandeurMode!.isNotEmpty &&
        assistantComplet &&
        listeProvinceEducation.isNotEmpty &&
        messageC.text.trim().isNotEmpty &&
        position != null &&
        !(position!.latitude == 0 && position!.longitude == 0);
  }

  Future<void> _envoyer(BuildContext context) async {
    if (nomC.text.trim().isEmpty) {
      messageErreur("Erreur", "Veuillez renseigner le nom du plaignant");
    } else if (postnomC.text.trim().isEmpty) {
      messageErreur("Erreur", "Veuillez renseigner le post-nom du plaignant");
    } else if (prenomC.text.trim().isEmpty) {
      messageErreur("Erreur", "Veuillez renseigner le prénom du plaignant");
    } else if (sexe == null) {
      messageErreur("Erreur", "Veuillez choisir le sexe du plaignant");
    } else if (telephoneC.text.trim().isEmpty) {
      messageErreur("Erreur", "Veuillez remplir le champ téléphone");
    } else if (emailC.text.trim().isNotEmpty &&
        !_emailValide(emailC.text.trim())) {
      messageErreur("Erreur", "Veuillez saisir une adresse email valide");
    } else if (profil == null) {
      messageErreur("Erreur", "Veuillez choisir le profil du plaignant");
    } else if (demandeurMode == null || demandeurMode!.isEmpty) {
      messageErreur("Erreur", "Veuillez préciser qui dépose la plainte");
    } else if (demandeurMode == "En assistance" &&
        (assistantNomC.text.trim().isEmpty ||
            assistantPostnomC.text.trim().isEmpty ||
            assistantPrenomC.text.trim().isEmpty ||
            assistantTelephoneC.text.trim().isEmpty)) {
      messageErreur(
        "Erreur",
        "Veuillez renseigner le nom, post-nom, prénom et téléphone de l'assistant",
      );
    } else if (listeProvinceEducation.isEmpty) {
      messageErreur("Erreur", "Veuillez choisir une province éducation");
    } else if (messageC.text.trim().isEmpty) {
      messageErreur("Erreur", "Veuillez remplir le champ message");
    } else if (position == null ||
        (position!.latitude == 0 && position!.longitude == 0)) {
      messageErreur(
        "Géolocalisation obligatoire",
        "Veuillez obtenir votre position avant d'envoyer la plainte.",
      );
    } else {
      final envoyeur =
          "${nomC.text.trim()} ${postnomC.text.trim()} ${prenomC.text.trim()}"
              .trim();
      final provinceEducation = listeProvinceEducation.length > pe
          ? listeProvinceEducation[pe]
          : listeProvinceEducation.first;

      var connectivityResult = await (Connectivity().checkConnectivity());
      //
      if (connectivityResult.contains(ConnectivityResult.mobile) ||
          connectivityResult.contains(ConnectivityResult.wifi)) {
        //
        Map<String, dynamic> utilisateur = {
          "nom": nomC.text.trim(),
          "postnom": postnomC.text.trim(),
          "prenom": prenomC.text.trim(),
          "envoyeur": envoyeur,
          "sexe": sexe,
          "etablissement": etablissementC.text.trim(),
          "profil": profil,
          "telephone": telephoneC.text.trim(),
          "email": emailC.text.trim(),
          "destinateur": "",
          "id_tiquet": a,
          "message": messageC.text,
          "id_statut": 0,
          "piecejointe_id": "",
          "reference": getReference(),
          "date": "${DateTime.now()}",
          "province": "${listeProvince[p]}",
          "province_education": provinceEducation,
          "latitude": position?.latitude ?? 0.0,
          "longitude": position?.longitude ?? 0.0,
          "demandeurType": demandeurMode == "En assistance"
              ? "assiste"
              : "lui_meme",
          "assistantNom": demandeurMode == "En assistance"
              ? assistantNomC.text.trim()
              : "",
          "assistantPostnom": demandeurMode == "En assistance"
              ? assistantPostnomC.text.trim()
              : "",
          "assistantPrenom": demandeurMode == "En assistance"
              ? assistantPrenomC.text.trim()
              : "",
          "assistantTelephone": demandeurMode == "En assistance"
              ? assistantTelephoneC.text.trim()
              : "",
          "assistantAffinite": demandeurMode == "En assistance"
              ? affiniteAssistant
              : "",
          "envoyer": "oui"
        };

        _reinitialiser();
        List<Map<String, dynamic>> l = [];
        for (var element in depotController.listeFichier) {
          l.add(element);
        }
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) {
              return Transfere1(utilisateur, l);
            },
          ),
        );
        depotController.listeFichier.clear();
      } else {
        //
        var box = GetStorage();
        //
        List<Map<String, dynamic>> l = [];
        for (var element in depotController.listeFichier) {
          l.add(element);
        }

        var ref = getReference();
        Map<String, dynamic> utilisateur = {
          "nom": nomC.text.trim(),
          "postnom": postnomC.text.trim(),
          "prenom": prenomC.text.trim(),
          "envoyeur": envoyeur,
          "sexe": sexe,
          "etablissement": etablissementC.text.trim(),
          "profil": profil,
          "telephone": telephoneC.text.trim(),
          "email": emailC.text.trim(),
          "destinateur": "",
          "id_tiquet": a,
          "message": messageC.text,
          "id_statut": 0,
          "piecejointe_id": "",
          "reference": ref,
          "date": "${DateTime.now()}",
          "province": "${listeProvince[p]}",
          "province_education": provinceEducation,
          "latitude": position?.latitude ?? 0.0,
          "longitude": position?.longitude ?? 0.0,
          "demandeurType": demandeurMode == "En assistance"
              ? "assiste"
              : "lui_meme",
          "assistantNom": demandeurMode == "En assistance"
              ? assistantNomC.text.trim()
              : "",
          "assistantPostnom": demandeurMode == "En assistance"
              ? assistantPostnomC.text.trim()
              : "",
          "assistantPrenom": demandeurMode == "En assistance"
              ? assistantPrenomC.text.trim()
              : "",
          "assistantTelephone": demandeurMode == "En assistance"
              ? assistantTelephoneC.text.trim()
              : "",
          "assistantAffinite": demandeurMode == "En assistance"
              ? affiniteAssistant
              : "",
          "envoyer": "non"
        };

        _reinitialiser();
        //
        Historique historique = Historique();
        //
        Database db = await historique.openDB();
        try {
          await db.insert("historique", utilisateur);
        } catch (e) {
          print("Erreur sauvegarde historique locale: $e");
        }
        // Très important pour envoyer les fichiers plus tard : paths uniquement
        box.write(ref, listeFichierSave);
        //
        depotController.listeFichier.clear();
        l.clear();
        //
        showDialog(
          context: context,
          builder: (context) {
            return AlertDialog(
              title: const Text("Plainte enregistrée"),
              content: const Text(
                  "Cliquez dans historique en haut à droite pour l'envoyer."),
              actions: [
                IconButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  icon: const Icon(Icons.check),
                ),
              ],
            );
          },
        );
      }
    }
  }

  void _reinitialiser() {
    nomC.clear();
    postnomC.clear();
    prenomC.clear();
    telephoneC.clear();
    emailC.clear();
    etablissementC.clear();
    messageC.clear();
    assistantNomC.clear();
    assistantPostnomC.clear();
    assistantPrenomC.clear();
    assistantTelephoneC.clear();
    sexe = null;
    profil = null;
    demandeurMode = "Pour moi-même";
    affiniteAssistant = "Parents";
    a = 0;
    p = 0;
    pe = 0;
    position = null;
    listeFichierSave.clear();
  }

  bool _emailValide(String e) {
    return RegExp(r'^[\w\.\-]+@[\w\-]+\.[\w\.\-]+$').hasMatch(e);
  }

  messageErreur(String titre, String message) {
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
}

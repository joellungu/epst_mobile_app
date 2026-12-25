import 'package:epst_app/splash.dart';
import 'package:epst_app/utils/depotcontroler.dart';
import 'package:epst_app/vues/accueil.dart';
import 'package:epst_app/vues/ige/documents_certificatifs/document_certificatif_controller.dart';
import 'package:epst_app/vues/magasin/magasin_controller.dart';
import 'package:epst_app/vues/ministre/linistre_controller.dart';
import 'package:epst_app/vues/plainte/depotplainte_controller.dart';
import 'package:epst_app/vues/reforme/reforme_controller.dart'; 
import 'package:epst_app/vues/sg/sg_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:smart_keslassi_parent/utils/environnement.dart';
import 'vues/formation/cursus/login/login_enseignant/login_controller.dart';
import 'vues/identification/identification_controller.dart';
import 'vues/ige/demande_identification/demande_identification_controller.dart';
import 'vues/ige/demande_transfere/transfere_controller.dart';
import 'vues/ige/palmares/palmares_controller.dart';
import 'vues/ige/resultat_exetat/resultat_controller.dart';
import 'vues/ige/sernie/sernie_controller.dart';
import 'vues/mutuelle/mutuelle_controller.dart';
import 'widgets/paiement_controller.dart';
import 'package:flutter_quill/flutter_quill.dart' as t;
import 'package:flutter_localizations/flutter_localizations.dart';

//
List liste_ecoles = [];
List liste_antennes = [];
RxString annee = "".obs;
RxMap ecole = {"ecole": "", "province": ""}.obs;
//
RxMap antenne = {"antenne": "", "province": ""}.obs;
RxMap ecole_sernie = {"ecole": "", "code_ecole": ""}.obs;
//
RxString option = "Option".obs;
RxMap ecole1 = {"ecole": "", "province": ""}.obs;
RxMap ecole2 = {"ecole": "", "province": ""}.obs;
RxBool loadPayment = false.obs;
RxMap infoPayment = {}.obs;
//

void main() async {
  //
  WidgetsFlutterBinding.ensureInitialized();
  //
  await GetStorage.init();
  // La recette de l'espace parent range ses données à part.
  await EnvironnementParent.preparerStockage();
  //
  /*
  HttpClient client = HttpClient()
    ..connectionFactory = (Uri uri, String? proxyHost, int? proxyPort) async {
      if (proxyHost != null && proxyPort != null) {
        return Socket.startConnect(proxyHost, proxyPort);
      }
      final ipv4addresses = await InternetAddress.lookup(uri.host,
          type: InternetAddressType.IPv4);
      // Should actually iterate over every address until we get a successful
      // connection.
      return Socket.startConnect(ipv4addresses.first, uri.port);
    };

  final request =
      await client.getUrl(Uri.https('epstserveur.herokuapp.com', '/'));
  final response = await request.done;
  print("statusCode: ${response.statusCode}");
  print("statusCode: ${response.contentLength}");
  print("statusCode: ${response.toString()}");
  client.close();
  */

  //
  DepotController depotController = Get.put(DepotController());
  //
  SgController sgController = Get.put(SgController());
  //
  DepotPlainteController depotPlainteController =
      Get.put(DepotPlainteController());
  DemandeIdentificationController demandeIdentificationController =
      Get.put(DemandeIdentificationController());
  Get.put(PaiementController());
  Get.put(MagasinController());
  Get.put(IdentificationController());
  Get.put(PalmaresController());
  Get.put(ReformeController());
  Get.put(DemandeDocumentController());
  Get.put(TransfereController());
  Get.put(ResultatController());
  MutuelleController mutuelleController = Get.put(MutuelleController());
  SernieController sernieController = Get.put(SernieController());
  MinistreController ministreController = Get.put(MinistreController());
  //
  LoginEnseignantController loginEnseignantController =
      Get.put(LoginEnseignantController());
  //
  runApp(
    EduNcApp(),
  );
  //Timer(const Duration(seconds: 5), () {
  //load();
  //});
  //
}

class EduNcApp extends StatelessWidget {
  EduNcApp({
    Key? key,
  }) : super(key: key);

  //late Widget vue;

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'EDU-NC',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          titleTextStyle: TextStyle(
            fontSize: 20,
            color: Colors.black,
          ),
        ),
      ),
      //
      localizationsDelegates: const [
        t.FlutterQuillLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('en'),
        Locale('fr'),
        // ajoute d'autres langues si besoin
      ],
      //
      home: Splash(),
      /*
      home: UpgradeAlert(
        child: vue,
      ),
      */
    );
  }
}
/*
*/

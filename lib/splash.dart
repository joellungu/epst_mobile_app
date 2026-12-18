import 'dart:async';

import 'package:epst_app/politique.dart';
import 'package:epst_app/vues/accueil.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter/services.dart';
import 'package:get_storage/get_storage.dart';
import 'main.dart';
import 'utils/synchronisation.dart';

class Splash extends StatelessWidget {
  //
  var box = GetStorage();
  //
  Future<int> load() async {
    //
    Synchronisation.synchroEcole();
    Synchronisation.synchroAgens();
    Synchronisation.synchroClasseCours();
    //
    var r = await rootBundle.loadString("assets/ecoles.txt");
    List l1 = r.split('\n');
    int t = 0;
    for (String e in l1) {
      t++;
      liste_ecoles.add({
        "ecole": e.split(',')[1],
        "province": e.split(',')[2],
        "code_ecole": e.split(',')[3]
      });
    }
    //print("cool c'est finit $t");
    var a = await rootBundle.loadString("assets/antenne.txt");
    List la = a.split('\n');
    int x = 0;
    for (String e in la) {
      //print("la valeur: $e");
      //t++;
      if (e.split(';').length > 2) {
        liste_antennes.add({
          "antenne": e.split(';')[1],
          "code": e.split(';')[2],
          "province": e.split(';')[3]
        });
      }
    }
    //
    return 1;
    //
    // liste_ecoles.forEach((element) {
    //   print(element);
    // });
  }

  Splash({Key? key}) : super(key: key) {
    //
  }
  Widget getView() {
    Timer(const Duration(seconds: 4), () {
      bool lu = box.read("lu") ?? false;
      if (lu) {
        Get.offAll(const Accueil());
      } else {
        Get.offAll(PolitiqueConfidenciel(true));
      }
    });
    //
    return _layout(chargement: true);
  }

  /// Mise en page de l'écran de démarrage :
  /// logo EDUC-APP au centre, logos Ministère + UNESCO côte à côte en bas.
  Widget _layout({required bool chargement}) {
    final taille = Get.size;
    return SafeArea(
      child: Column(
        children: [
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  width: taille.width * 0.7,
                  height: taille.height * 0.45,
                  child: Image.asset(
                    "assets/Logo EDUC-APP-FINAL.png",
                    fit: BoxFit.contain,
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  height: 40,
                  width: 40,
                  child: chargement ? const CircularProgressIndicator() : null,
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            child: SizedBox(
              height: 55,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    flex: 3,
                    child: Image.asset(
                      "assets/logo_min_edu_nc.png",
                      fit: BoxFit.contain,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Flexible(
                    flex: 2,
                    child: Image.asset(
                      "assets/unesco.png",
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) {
                        print("Erreur de chargement du logo UNESCO");
                        print("ERREUR: $__, $___ ");
                        return const SizedBox.shrink();
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder(
        future: load(),
        builder: (c, t) {
          if (t.hasData) {
            return getView();
          } else if (t.hasError) {
            return Container(
              color: Colors.red,
            );
          }
          return _layout(chargement: false);
        },
      ),
    );
  }
}

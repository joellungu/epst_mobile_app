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
    try {
      Synchronisation.synchroEcole();
      Synchronisation.synchroAgens();
      Synchronisation.synchroClasseCours();
      //
      final r = await rootBundle.loadString("assets/ecoles.txt");
      liste_ecoles.clear();
      for (final ligne in r.split('\n')) {
        final parts = ligne.trim().split(',');
        if (parts.length >= 4) {
          liste_ecoles.add({
            "ecole": parts[1],
            "province": parts[2],
            "code_ecole": parts[3],
          });
        }
      }
      //
      final a = await _chargerTexteAntennes();
      if (a != null) {
        liste_antennes.clear();
        for (final ligne in a.split('\n')) {
          final parts = ligne.trim().split(';');
          if (parts.length >= 4) {
            liste_antennes.add({
              "antenne": parts[1],
              "code": parts[2],
              "province": parts[3],
            });
          }
        }
      }
    } catch (e) {
      // Ne jamais bloquer le demarrage si un asset est absent ou illisible.
      debugPrint("Chargement des assets impossible : $e");
    }
    //
    return 1;
  }

  Future<String?> _chargerTexteAntennes() async {
    const candidats = [
      "assets/antenne.txt",
      "packages/enseignement_en_ligne/assets/antenne.txt",
    ];
    for (final chemin in candidats) {
      try {
        return await rootBundle.loadString(chemin);
      } catch (_) {
        // On essaie le chemin suivant.
      }
    }
    debugPrint("Fichier assets/antenne.txt introuvable ou illisible.");
    return null;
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

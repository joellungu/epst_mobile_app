import 'package:epst_app/main.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class RechercheAnnee extends SearchDelegate {
  List<String> liste_annee = [];

  RechercheAnnee() {
    liste_annee = _genererAnneesDepuis1967();
  }

  /// Genere la liste a chaque ouverture a partir de l'horloge de l'appareil :
  /// l'annee maximale s'incremente donc automatiquement chaque annee.
  static List<String> _genererAnneesDepuis1967({DateTime? maintenant}) {
    final anneeCourante = (maintenant ?? DateTime.now()).year;
    return [
      for (int annee = anneeCourante; annee >= 1967; annee--)
        "$annee-${annee + 1}",
    ];
  }
  @override
  List<Widget>? buildActions(BuildContext context) {
    return [
      IconButton(
        onPressed: () {
          query = "";
        },
        icon: const Icon(Icons.clear),
      )
    ];
  }

  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(
      onPressed: () {
        close(context, null);
      },
      icon: const Icon(Icons.arrow_back),
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    List<String> matchQuery = [];
    for (var annee in liste_annee) {
      if (annee.toLowerCase().contains(query.toLowerCase())) {
        //var result = matchQuery[]
        matchQuery.add(annee);
      }
    }
    return ListView.builder(
      itemCount: matchQuery.length,
      itemBuilder: (context, index) {
        var result = matchQuery[index];
        return ListTile(
          title: Text(result),
          onTap: () {
            //
            annee.value = result;
            print("salut");
            Get.back();
            //
          },
        );
      },
    );
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    List<String> matchQuery = [];
    for (var annee in liste_annee) {
      if (annee.toLowerCase().contains(query.toLowerCase())) {
        //var result = matchQuery[]
        matchQuery.add(annee);
      }
    }
    return ListView.builder(
      itemCount: matchQuery.length,
      itemBuilder: (context, index) {
        var result = matchQuery[index];
        return ListTile(
          title: Text(result),
          onTap: () {
            //
            annee.value = result;
            print("salut");
            Get.back();
            //
          },
        );
      },
    );
  }
}

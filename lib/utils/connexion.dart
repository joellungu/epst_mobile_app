import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart' as dio;
import 'package:epst_app/models/historiquedb.dart';
import 'package:epst_app/models/magasin.dart';
import 'package:epst_app/models/reforme.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

class Connexion {
  //
  //static var lien = 'http://localhost:8080/';
  //static var ws = 'localhost:8080';
  //
  static var lien = 'https://educ-app-serveur-43d00822f87c.herokuapp.com/';
  static var ws = 'educ-app-serveur-43d00822f87c.herokuapp.com';
  //
  static var lien2 = 'https://smartkelasi-7109ee9b9b9b.herokuapp.com/';
  //
  //static var lien = 'http://192.168.11.100:8080/';
  //static var ws = '192.168.11.100:8080';
  //
  //static var lien = 'http://10.0.2.2:8080/';
  //static var ws = '10.0.2.2:8080';
  //

  static Future<String> enregistrement(Map<String, dynamic> utilisateur) async {
    //
    print("utilisateur: ${json.encode(utilisateur)}");
    Historique h = Historique();
    Database db = await h.openDB();
    //
    var url = Uri.parse("${lien}plainte");
    //
    var response = await http.post(
      url,
      headers: {
        "Content-Type": "application/json",
      },
      body: json.encode(utilisateur),
    );
    //print('Response status: ${response.statusCode}');
    //print('Response body: ${response.body}');
    //
    //print(response);
    if (response.statusCode == 200 || response.statusCode == 201) {
      Map<String, dynamic> r = jsonDecode(response.body);
      if ("${r["save"]}" == "0") {
        return "0";
      } else {
        //
        try {
          await db.insert("historique", utilisateur);
        } catch (e) {
          print("Erreur sauvegarde historique locale: $e");
        }
        //
        return "${r["save"]}";
      }
    } else {
      return "0";
    }
    //return "${response.body}";
  }

  //
  static Future<String> enregistrementPiecejointe(
      String id, List<Map<String, dynamic>> e) async {
    //
    //

    e.forEach(
      (element) async {
        ///$id/${element["type"]}
        var url = Uri.parse("${lien}piecejointe");
        //element ;
        //var stream = new http.ByteStream(DelegatingStream.typed(element["type"]));
        var length = await element["length"];
        //print("------------------------");
        //print(element["type"]);
        //print(id);
        //print("------------------------");
        //List<String> extT = element.path.split(".");
        //String ext = extT.last;
        //substring(element.path.length - 4, element.path.length)
/*
      var request = http.MultipartRequest("POST", url);
      var multipartFile = http.MultipartFile(
          'file', Stream.value(element["data"]), length,
          filename: "gichier.${element["data"]}");
      //contentType: new MediaType('image', 'png'));

      request.files.add(multipartFile);
      var response = await request.send();
      print(response.statusCode);
      response.stream.transform(utf8.decoder).listen((value) {
        print(value);
      });
*/

        Map<String, dynamic> map = {
          "piecejointe_id": id,
          "donne": element["data"],
          "type": element["type"]
        };
        var response = await http.post(
          url,
          headers: {
            "Content-Type": "multipart/form-data", //"application/json",
          },
          body: element["data"],
        );
        //
        //print("_____________: ${response.body}");
        //print("_____________: ${response.headers}");
        //print("_____________: ${response.statusCode}");
        //print("_____________: ${response.contentLength}");
      },
    );

    return "";
  }

  //
  static Future<bool> liste_magasin1(int type) async {
    List<Map<String, dynamic>> liste1 = [];
    List<Map<String, dynamic>> liste2 = [];
    //List<Map<String, dynamic>>
    //
    var url = Uri.parse("${lien}magasin/all/$type");
    var response = await http.get(url);
    //
    Magasin magasin = Magasin();
    Reforme reforme = Reforme();
    //
    var box = GetStorage();
    //
    var l1 = box.read("magasin");
    var l2 = box.read("reforme");
    //
    if (l1 != null) {}
    //
    List repListe = json.decode(response.body);
    //
    //
    for (var element in repListe) {
      Map<String, dynamic> e = element;
      //print(e);
      if (type == 1) {
        liste1.add(e);
      } else {
        liste2.add(e);
      }
      //db.insert(type == 1 ? "magasin" : "reforme", element); //
      if (box.read("${e["id"]}") == null) {
        //print("+++++++++***:pas deja:***");
        _write("${e["id"]}", e["extention"]);
      } else {
        //print("+++++++++***:deja:***");
        //print(":::: $l1");
      }
    }

    //
    liste1.isEmpty ? box.write("magasin", l1) : box.write("magasin", liste1);
    liste2.isEmpty ? box.write("reforme", l2) : box.write("reforme", liste2);
    //box.write("reforme", liste2);

    return false;
  }

  static Future<bool> liste_magasin(int type) async {
    try {
      //var response = await dio.Dio().get('http://www.google.com');
      List<Map<String, dynamic>> liste1 = [];
      List<Map<String, dynamic>> liste2 = [];
      //List<Map<String, dynamic>>
      //
      //var url = Uri.parse(lien + "magasin/all/$type");
      //var response = await http.get(url);
      var response = await dio.Dio().get("${lien}magasin/all/$type");
      //
      Magasin magasin = Magasin();
      Reforme reforme = Reforme();
      //
      var box = GetStorage();
      //
      var l1 = box.read("magasin");
      var l2 = box.read("reforme");
      //
      if (l1 != null) {}
      //
      print(response.data);
      List repListe = response.data;
      //
      for (var element in repListe) {
        Map<String, dynamic> e = element;
        print(e);
        if (type == 1) {
          liste1.add(e);
        } else {
          liste2.add(e);
        }
        //db.insert(type == 1 ? "magasin" : "reforme", element); //
        if (box.read("${e["id"]}") == null) {
          print("+++++++++***:pas deja:***");
          _write("${e["id"]}", e["extention"]);
        } else {
          print("+++++++++***:deja:***");
          //print(":::: $l1");
        }
      }

      //
      liste1.isEmpty ? box.write("magasin", l1) : box.write("magasin", liste1);
      liste2.isEmpty ? box.write("reforme", l2) : box.write("reforme", liste2);
      //box.write("reforme", liste2);

      return false;
      print(response);
    } catch (e) {
      print(e);
      return true;
    }
  }

  //
  static _write(String id, String extension) async {
    var box = GetStorage();
    //
    final Directory directory = await getApplicationDocumentsDirectory();

    final File file = File('${directory.path}/$id.$extension');
    bool v = await Directory('${directory.path}/$id.$extension').exists();
    if (!v) {
      Map<String, dynamic> m = await getMagasin(id);
      box.write(id, base64Decode(m["piecejointe"]));
      File f = await file.writeAsBytes(base64Decode(m["piecejointe"])); //
      bool b = await f.exists();
      print("Fichier crée avec succé ! $b");
    }
    //
  }

  //
  static Future<Map<String, double>> getTarifsDocuments() async {
    final tarifs = <String, double>{};
    try {
      final url = Uri.parse("${lien}documentscolaire/tarifs");
      final response = await http.get(url);
      if (response.statusCode == 200 || response.statusCode == 201) {
        final dynamic decoded = json.decode(utf8.decode(response.bodyBytes));
        if (decoded is List) {
          for (final element in decoded) {
            if (element is! Map) continue;
            final type = '${element['typeDocument'] ?? element['type'] ?? ''}'.trim();
            final rawPrix = element['prix'];
            final prix = rawPrix is num
                ? rawPrix.toDouble()
                : double.tryParse('$rawPrix'.replaceAll(',', '.'));
            if (type.isNotEmpty && prix != null && prix >= 0) {
              tarifs[type] = prix;
            }
          }
        }
      }
    } catch (e) {
      print("Erreur tarifs documents: $e");
    }
    return tarifs;
  }

  //
  static Future<List<String>> getThematiquesPlainte() async {
    final themes = <String>[];
    try {
      final url = Uri.parse("${lien}plainte/thematiques");
      final response = await http.get(url);
      if (response.statusCode == 200 || response.statusCode == 201) {
        final dynamic decoded = json.decode(utf8.decode(response.bodyBytes));
        if (decoded is List) {
          for (final element in decoded) {
            final libelle = '$element'.trim();
            if (libelle.isNotEmpty) themes.add(libelle);
          }
        }
      }
    } catch (e) {
      print("Erreur thematiques plainte: $e");
    }
    return themes;
  }

  //
  static Future<Map<String, dynamic>> getMagasin(String id) async {
    Map<String, dynamic> t = {};
    //
    var url = Uri.parse("${lien}magasin/$id");
    var response = await http.get(url);
    t = jsonDecode(response.body);
    //
    return t;
  }
  //
}

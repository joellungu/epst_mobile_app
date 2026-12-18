import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:epst_app/utils/connexion.dart';
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:percent_indicator/percent_indicator.dart';

final dio = Dio();

class Transfere1 extends StatefulWidget {
  Map<String, dynamic>? utilisateur;
  List<Map<String, dynamic>> listeFichier = [];
  //
  Transfere1(this.utilisateur, this.listeFichier, {Key? key}) : super(key: key);
  //
  @override
  State<StatefulWidget> createState() {
    return _Transfere1();
  }
}

class _Transfere1 extends State<Transfere1> {
  Future<String> send() async {
    String rep = await Connexion.enregistrement(widget.utilisateur!);
    print("______________:   $rep");
    return rep;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder(
        future: send(),
        builder: (context, snapshot) {
          if (snapshot.hasData) {
            if (snapshot.data != "0") {
              if (widget.listeFichier.isNotEmpty) {
                return Transfere2(
                    "${json.decode("${snapshot.data}")}", widget.listeFichier);
              } else {
                return const VueFin(erreur: false);
              }
            } else {
              return const Center(
                child:
                    Text("La plainte n'a pas été déposé! erreur au serveur."),
              );
            }
          } else if (snapshot.hasError) {
            return Center(
              child: Text(
                  "Un probleme est survenu lors de l'envois de la plainte\ncode: ${snapshot.error}"),
            );
          }

          return Column(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Container(
                height: 40,
                width: 40,
                alignment: Alignment.center,
                child: const CircularProgressIndicator(),
              ),
              Container(
                height: 50,
                alignment: Alignment.center,
                child: const Text("Envois de votre plainte en cours..."),
              ),
            ],
          );
        },
      ),
    );
  }
}

class Transfere2 extends StatefulWidget {
  String piecejointeId;
  List<Map<String, dynamic>> listeFichier = [];
  Transfere2(this.piecejointeId, this.listeFichier, {Key? key})
      : super(key: key);
  //
  @override
  State<StatefulWidget> createState() {
    return _Transfere2();
  }
}

class _Transfere2 extends State<Transfere2> {
  int t = 0;
  bool mx = true;
  int _envoyes = 0;
  bool _fini = false;
  bool _erreur = false;

  void _surProgression(bool ok) {
    if (!mounted) return;
    if (!ok) _erreur = true;
    _envoyes++;
    if (_envoyes >= widget.listeFichier.length) {
      setState(() => _fini = true);
      Timer(const Duration(seconds: 3), () {
        if (mounted) {
          Navigator.of(context).popUntil((r) => r.isFirst);
        }
      });
    } else {
      setState(() {});
    }
  }

  Future<void> send() async {
    //String rep = await Connexion.enregistrementPiecejointe(
    //widget.piecejointeId, widget.listeFichier);
    widget.listeFichier.forEach(
      (element) async {
        //https://epstapp.herokuapp.com
        var url = Uri.parse(
            "${Connexion.lien}piecejointe/${widget.piecejointeId}/${element["type"]}");
        //element ; ${widget.piecejointeId}/${element["type"]}
        //var stream = new http.ByteStream(DelegatingStream.typed(element["type"]));
        var length = await element["length"];
        print("------------------------");
        print(element["type"]);
        print(widget.piecejointeId);
        print("------------------------");
        /*
        Map<String, dynamic> map = {
          "piecejointe_id": widget.piecejointeId,
          "donne": element["data"],
          "type": element["type"]
        };
        */

        //

        // var res = await request.send();
        // if (res.statusCode == 201 || res.statusCode == 200) {
        //   print(res.statusCode);
        //   print("cool");
        //   print("cool: rep: ${res.headers}");
        //   print("cool: rep: ${res.stream}");
        // } else {
        //   print(res.statusCode);
        //   print("pas cool");
        //   print("cool: rep: ${res.headers}");
        //   print("cool: rep: ${res.stream}");
        // }

        ///
        var response = await http.post(url,
            headers: {
              "Content-Type":
                  "application/octet-stream" //"application/json", //"multipart/form-data", //
            },
            body: element["data"] //jsonEncode(map),
            //element["data"],
            );
        //
        if (response.statusCode == 201 || response.statusCode == 200) {
          setState(() {
            t++;
          });
        }
        //
        print("_____________: ${response.body}");
        print("_____________: ${response.headers}");
        print("_____________: ${response.statusCode}");
        print("_____________: ${response.contentLength}");
      },
    );
    Timer(const Duration(seconds: 1), () {
      setState(() {
        mx = false;
      });
    });
    //return rep;
  }

  Widget message(String message) {
    Timer(const Duration(seconds: 5), () {
      //
      Navigator.of(context).pop();
    });
    return Container(
      height: 50,
      alignment: Alignment.center,
      child: Text(message),
    );
  }

  @override
  void initState() {
    //
    //send();
    //
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    if (_fini) {
      return Scaffold(body: VueFin(erreur: _erreur));
    }
    return Scaffold(
      appBar: AppBar(
        title: const Text("Envois piece jointe"),
      ),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Card(
            elevation: 1,
            child: SizedBox(
              height: 100,
              width: 100,
              child: Icon(
                Icons.check_circle_outline,
                color: Colors.green,
                size: 70,
              ),
            ),
          ),
          Expanded(
            flex: 1,
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: List.generate(
                widget.listeFichier.length,
                (index) => ProgressionIndication(
                  widget.listeFichier[index],
                  widget.piecejointeId,
                  onTermine: _surProgression,
                ),
              ),
            ),
          ),
          // Container(
          //   height: 40,
          //   alignment: Alignment.center,
          //   child: Text(
          //       "Nombre d'element envoyé : $t sur un total de : ${widget.listeFichier.length}"),
          // ),
        ],
      ),
    );
  }
}

class ProgressionIndication extends StatefulWidget {
  Map? e;
  String piecejointeId;
  final void Function(bool ok)? onTermine;
  ProgressionIndication(this.e, this.piecejointeId,
      {Key? key, this.onTermine})
      : super(key: key);
  @override
  State<StatefulWidget> createState() {
    //
    return _ProgressionIndication();
  }
}

class _ProgressionIndication extends State<ProgressionIndication> {
  //
  String percentage = "";
  double pr = 0.0;
  //

  send() async {
    bool ok = false;
    try {
      var res = await dio.post(
        "${Connexion.lien}piecejointe/${widget.piecejointeId}/${widget.e!["type"]}",
        data: widget.e!["data"],
        onSendProgress: (int sent, int total) {
          percentage = (sent / total * 100).toStringAsFixed(2);
          pr = double.parse(percentage);
          print("::::::::: $percentage ");
          if (mounted) {
            setState(() {});
          }
        },
      );
      ok = res.statusCode == 200 || res.statusCode == 201;
    } catch (e) {
      ok = false;
    }
    widget.onTermine?.call(ok);
  }

  @override
  void initState() {
    //
    send();
    //
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: Padding(
            padding: const EdgeInsets.only(left: 15),
            child: Text(
              "${widget.e!['name']}.${widget.e!['type']}",
              style: const TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        const SizedBox(
          height: 5,
        ),
        Container(
          alignment: Alignment.centerLeft,
          padding: const EdgeInsets.all(5),
          height: 35,
          width: double.maxFinite,
          child: LinearPercentIndicator(
            width: 300,
            lineHeight: 20.0,
            percent: pr / 100,
            center: Text(
              "$pr %",
              style: const TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
            backgroundColor: Colors.grey.shade400,
            progressColor: Colors.blue.shade700,
          ),
        )
      ],
    );
  }
}

class VueFin extends StatelessWidget {
  final bool erreur;
  const VueFin({Key? key, required this.erreur}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              erreur ? Icons.error_outline : Icons.check_circle_outline,
              size: 90,
              color: erreur ? Colors.red : Colors.green,
            ),
            const SizedBox(height: 20),
            Text(
              erreur
                  ? "Certaines pièces n'ont pas pu être envoyées."
                  : "Votre plainte a été envoyée avec succès !",
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              erreur
                  ? "Vous pouvez réessayer depuis l'historique."
                  : "Elle sera traitée dans le délai requis.",
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, color: Colors.black54),
            ),
            const SizedBox(height: 30),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.of(context).popUntil((r) => r.isFirst);
              },
              icon: const Icon(Icons.home_outlined),
              label: const Text("Retour à l'accueil"),
            ),
          ],
        ),
      ),
    );
  }
}

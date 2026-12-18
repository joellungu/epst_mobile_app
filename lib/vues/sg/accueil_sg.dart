import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:epst_app/vues/ige/ige.dart';
import 'package:epst_app/vues/magasin/magasine.dart';
import 'package:epst_app/vues/sg/sg.dart';
import 'package:epst_app/widgets/noConnectingPage.dart';
import 'package:flutter/material.dart';

class AccueilSg extends StatefulWidget {
  @override
  State<StatefulWidget> createState() {
    //
    return _AccueilSg();
  }
}

class _AccueilSg extends State<AccueilSg> {
  //
  bool _isConnected = false;
  late final Connectivity _connectivity;
  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;
  //

  Future<void> _checkConnection() async {
    final results = await _connectivity.checkConnectivity();
    if (!mounted) return;
    _updateConnectionStatus(results);

    // On écoute les changements en direct
    await _connectivitySubscription?.cancel();
    _connectivitySubscription =
        _connectivity.onConnectivityChanged.listen(_updateConnectionStatus);
  }

  void _updateConnectionStatus(List<ConnectivityResult> results) {
    if (!mounted) return;
    final connected = results.any((r) => r != ConnectivityResult.none);
    if (_isConnected == connected) return;
    setState(() => _isConnected = connected);
  }

  //
  @override
  void initState() {
    super.initState();
    //
    _connectivity = Connectivity();
    //
    _checkConnection();
    //
  }

  @override
  void dispose() {
    _connectivitySubscription?.cancel();
    super.dispose();
  }

  //
  @override
  Widget build(BuildContext context) {
    //
    return DefaultTabController(
      length: 3, // Nombre d'onglets pour chaque TabBar
      child: Scaffold(
        body: Column(
          children: [
            // TabBar 1
            TabBar(
              dividerColor: Colors.white,
              indicatorColor: Colors.black,
              labelStyle: TextStyle(color: Colors.black),
              unselectedLabelColor: Colors.grey,
              isScrollable: true,
              tabAlignment: TabAlignment.center,
              tabs: [
                Tab(icon: Icon(Icons.business_outlined, size: 20), text: 'Secretariat général'),
                Tab(icon: Icon(Icons.bar_chart_outlined, size: 20), text: 'Statistiques'),
                Tab(icon: Icon(Icons.folder_open_outlined, size: 20), text: 'Documents admin'),
              ],
            ),
            const SizedBox(height: 10),
            // TabBarView pour le contenu
            Expanded(
              child: TabBarView(
                children: [
                  _isConnected ? SecretariaGeneral() : NoConnectionPage(),
                  _isConnected
                      ? Center(child: Text('Contenu Tab 2'))
                      : NoConnectionPage(),
                  Magasine(
                    type: 3,
                    localData: _isConnected,
                  )
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
  //
}

import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class Historique {
  var database;

  Historique();

  Future<Database> openDB() async {
    // Get a location using getDatabasesPath
    var databasesPath = await getDatabasesPath();
    String path1 = join(databasesPath, 'plainte1.db');
    String path2 = join(databasesPath, 'plainte2.db');

    // Delete the database
    //await deleteDatabase(path1);

    // open the database
    database = await openDatabase(path1, version: 4,
        onCreate: (Database db, int version) async {
      // When creating the db, create the table
      await db.execute("""CREATE TABLE historique 
          (
          envoyeur VARCHAR,
          telephone VARCHAR,
          email VARCHAR,
          destinateur VARCHAR,
          id_tiquet VARCHAR,
          message TEXT VARCHAR,
          id_statut VARCHAR,
          piecejointe_id VARCHAR,
          reference VARCHAR,
          date VARCHAR,
          province VARCHAR,
          envoyer VARCHAR,
          nom VARCHAR,
          postnom VARCHAR,
          prenom VARCHAR,
          sexe VARCHAR,
          etablissement VARCHAR,
          profil VARCHAR,
          province_education VARCHAR,
          latitude REAL,
          longitude REAL,
          demandeurType VARCHAR,
          assistantNom VARCHAR,
          assistantPostnom VARCHAR,
          assistantPrenom VARCHAR,
          assistantTelephone VARCHAR,
          assistantAffinite VARCHAR
        )""");
    }, onUpgrade: (Database db, int oldVersion, int newVersion) async {
      // Migration de la version 1 vers la version 2 : nouvelles colonnes MGP
      if (oldVersion < 2) {
        await db.execute("ALTER TABLE historique ADD COLUMN nom VARCHAR");
        await db.execute("ALTER TABLE historique ADD COLUMN postnom VARCHAR");
        await db.execute("ALTER TABLE historique ADD COLUMN prenom VARCHAR");
        await db.execute("ALTER TABLE historique ADD COLUMN sexe VARCHAR");
        await db.execute(
            "ALTER TABLE historique ADD COLUMN etablissement VARCHAR");
        await db.execute("ALTER TABLE historique ADD COLUMN profil VARCHAR");
        await db.execute(
            "ALTER TABLE historique ADD COLUMN province_education VARCHAR");
      }
      // Migration de la version 2 vers la version 3 : géolocalisation
      if (oldVersion < 3) {
        await db.execute("ALTER TABLE historique ADD COLUMN latitude REAL");
        await db.execute("ALTER TABLE historique ADD COLUMN longitude REAL");
      }
      // Migration de la version 3 vers la version 4 : déposant / assistant
      if (oldVersion < 4) {
        await db.execute(
            "ALTER TABLE historique ADD COLUMN demandeurType VARCHAR");
        await db.execute(
            "ALTER TABLE historique ADD COLUMN assistantNom VARCHAR");
        await db.execute(
            "ALTER TABLE historique ADD COLUMN assistantPostnom VARCHAR");
        await db.execute(
            "ALTER TABLE historique ADD COLUMN assistantPrenom VARCHAR");
        await db.execute(
            "ALTER TABLE historique ADD COLUMN assistantTelephone VARCHAR");
        await db.execute(
            "ALTER TABLE historique ADD COLUMN assistantAffinite VARCHAR");
      }
    });
    return database;
    /*
    // open the database
    database = await openDatabase(path2, version: 1,
        onCreate: (Database db, int version) async {
      // When creating the db, create the table
      await db.execute("""CREATE TABLE Piecejoint 
          (
          idmessage VARCHAR,
          idpiecejointe TEXT,
          piece blob
        )""");
    });
    */
  }

  savePlainte(Map<String, dynamic> plainte) async {
    List liste = plainte["piecejointe"];
    // Insert some records in a transaction
    await database!.transaction((txn) async {
      int id1 = await txn.rawInsert(
          'INSERT INTO Test(name, value, num) VALUES("some name", 1234, 456.789)');
    });
// Close the database
  }
}

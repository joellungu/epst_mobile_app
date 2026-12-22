import 'dart:io';
import 'dart:typed_data';

import 'package:epst_app/widgets/demande_form_style.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class ProcurationDocument {
  const ProcurationDocument({
    required this.bytes,
    required this.nom,
    required this.ext,
  });

  final Uint8List bytes;
  final String nom;
  final String ext;

  bool get estPdf => ext.toLowerCase() == 'pdf';
}

String extensionProcuration(String nom, {String fallback = 'jpg'}) {
  final propre = nom.trim();
  final index = propre.lastIndexOf('.');
  if (index >= 0 && index < propre.length - 1) {
    final ext = propre.substring(index + 1).toLowerCase();
    if (ext.isNotEmpty) return ext;
  }
  return fallback;
}

Future<ProcurationDocument?> choisirPhotoProcuration(
  BuildContext context,
) async {
  final ImageSource? source = await showModalBottomSheet<ImageSource>(
    context: context,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (ctx) {
      return SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text("Choisir dans la galerie"),
              onTap: () => Navigator.of(ctx).pop(ImageSource.gallery),
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text("Prendre une photo"),
              onTap: () => Navigator.of(ctx).pop(ImageSource.camera),
            ),
          ],
        ),
      );
    },
  );
  if (source == null) return null;

  final XFile? choix = await ImagePicker().pickImage(
    source: source,
    imageQuality: 85,
    maxWidth: 1800,
    maxHeight: 1800,
  );
  if (choix == null) return null;
  final bytes = await choix.readAsBytes();
  if (bytes.isEmpty) return null;
  final nom = choix.name.trim().isEmpty
      ? 'procuration_${DateTime.now().millisecondsSinceEpoch}.jpg'
      : choix.name.trim();
  return ProcurationDocument(
    bytes: bytes,
    nom: nom,
    ext: extensionProcuration(nom, fallback: 'jpg'),
  );
}

Future<ProcurationDocument?> choisirPdfProcuration() async {
  final FilePickerResult? result = await FilePicker.platform.pickFiles(
    type: FileType.custom,
    allowedExtensions: const ['pdf'],
    allowMultiple: false,
    withData: true,
  );
  if (result == null || result.files.isEmpty) return null;
  final PlatformFile file = result.files.single;
  Uint8List? bytes = file.bytes;
  if ((bytes == null || bytes.isEmpty) &&
      file.path != null &&
      file.path!.isNotEmpty) {
    bytes = await File(file.path!).readAsBytes();
  }
  if (bytes == null || bytes.isEmpty) return null;
  final nom = file.name.trim().isEmpty ? 'procuration.pdf' : file.name.trim();
  return ProcurationDocument(bytes: bytes, nom: nom, ext: 'pdf');
}

class ProcurationSection extends StatelessWidget {
  const ProcurationSection({
    required this.procuration,
    required this.onChoisirPhoto,
    required this.onChoisirPdf,
    required this.onRetirer,
    Key? key,
  }) : super(key: key);

  final ProcurationDocument? procuration;
  final VoidCallback onChoisirPhoto;
  final VoidCallback onChoisirPdf;
  final VoidCallback onRetirer;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const DemandeTitreSection(
          titre: "Procuration",
          icon: Icons.assignment_ind_outlined,
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: kDemandePrimaire.withOpacity(0.05),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: kDemandePrimaire.withOpacity(0.25)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                "Demande déposée par un tiers : joignez une procuration en photo ou en PDF.",
                style: TextStyle(
                  fontSize: 12.5,
                  color: Colors.black54,
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: boutonSecondaireDemande(
                      label: "Photo",
                      icon: Icons.photo_camera_outlined,
                      onPressed: onChoisirPhoto,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: boutonSecondaireDemande(
                      label: "PDF",
                      icon: Icons.picture_as_pdf_outlined,
                      onPressed: onChoisirPdf,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              if (procuration == null)
                Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.red.shade100),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.warning_amber_rounded,
                        size: 18,
                        color: Colors.red.shade700,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          "Procuration obligatoire (photo ou PDF).",
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: Colors.red.shade800,
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              else
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: Row(
                    children: [
                      if (procuration!.estPdf)
                        Container(
                          width: 52,
                          height: 52,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: Colors.red.shade50,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            Icons.picture_as_pdf_rounded,
                            color: Colors.red.shade700,
                            size: 30,
                          ),
                        )
                      else
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: Image.memory(
                            procuration!.bytes,
                            width: 52,
                            height: 52,
                            fit: BoxFit.cover,
                          ),
                        ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              procuration!.nom,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              procuration!.estPdf
                                  ? "Document PDF"
                                  : "Photo de procuration",
                              style: const TextStyle(
                                fontSize: 11,
                                color: Colors.black54,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: "Retirer la procuration",
                        onPressed: onRetirer,
                        icon: const Icon(Icons.close, size: 20),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

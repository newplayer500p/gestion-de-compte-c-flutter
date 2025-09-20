// lib/routes.dart
import 'package:flutter/material.dart';
import 'package:frontend/view/code/code_page.dart';
import 'package:frontend/view/compte/compte_page.dart';
import 'package:frontend/view/connexion/login.dart';
import 'package:frontend/view/connexion/sign_up.dart';
import 'package:frontend/view/dashBoard/accueille.dart';
import 'package:frontend/view/dashBoard/dash_board.dart';
import 'package:frontend/view/depot/depot_page.dart';
import 'package:frontend/view/log/log_page.dart';
import 'package:frontend/view/retrait/retrait_page.dart';
import 'package:frontend/view/scanner/qr_code_page.dart';
import 'package:frontend/view/transfer/transfer_page.dart';

final Map<String, WidgetBuilder> appRoutes = {
  '/': (context) => const AccueilPage(),
  '/login': (context) => const ConnexionPage(),
  '/signup': (context) => const InscriptionPage(),
  '/scanner': (context) => const QrCodePage(),
  '/code': (context) => const CodePage(), //page_pour_afficher_le_codeQR +export
  '/home': (context) => const DashboardPage(),
  '/depot': (context) => const DepotPage(),
  '/retrait': (context) => const RetraitPage(),
  '/transfert': (context) => const TransferPage(),
  '/compte': (context) => const ComptePage(), // A remplacer par la page compte
  '/log': (context) => const LogPage(),
};

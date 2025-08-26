import 'package:flutter/material.dart';
import 'package:sunmi_printer_plus/core/enums/enums.dart';
import 'package:sunmi_printer_plus/core/styles/sunmi_qrcode_style.dart';
import 'package:sunmi_printer_plus/core/styles/sunmi_text_style.dart';
import 'package:sunmi_printer_plus/core/sunmi/sunmi_printer.dart';
import 'package:sunmi_printer_plus/core/types/sunmi_column.dart';
import 'package:sunmi_printer_plus/sunmi_printer_plus.dart';

void main() {
  runApp(const App());
}

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter POS Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.black54),
      ),
      home: PrinterPOS(),
    );
  }
}

class PrinterPOS extends StatelessWidget {
  const PrinterPOS({super.key});

  final List<Map<String, dynamic>> cart = const [
    {"name": "Coca-Cola", "qty": 2, "price": 1.50},
    {"name": "Pizza Margherita", "qty": 1, "price": 8.00},
    {"name": "Eau Minérale", "qty": 3, "price": 1.00},
  ];

  double get total {
    return cart.fold(0.0, (sum, item) => sum + (item["qty"] * item["price"]));
  }

  Future<void> printReceipt(BuildContext context) async {
    try {
      // Titre
      await SunmiPrinter.printText(
        "RESTAURANT DEMO",
        style: SunmiTextStyle(
          bold: true,
          align: SunmiPrintAlign.CENTER,
          fontSize: 36,
        ),
      );

      await SunmiPrinter.lineWrap(1);

      // Articles
      await SunmiPrinter.printText(
        "Articles",
        style: SunmiTextStyle(bold: true, fontSize: 28),
      );

      await SunmiPrinter.lineWrap(1);

      for (var item in cart) {
        await SunmiPrinter.printRow(
          cols: [
            SunmiColumn(
              text: "${item['qty']}x ${item['name']}",
              width: 20,
              style: SunmiTextStyle(align: SunmiPrintAlign.LEFT),
            ),
            SunmiColumn(
              text: "${item['price'].toStringAsFixed(2)} €",
              width: 12,
              style: SunmiTextStyle(align: SunmiPrintAlign.RIGHT),
            ),
          ],
        );
      }

      await SunmiPrinter.line();

      // Total
      await SunmiPrinter.printRow(
        cols: [
          SunmiColumn(
            text: "TOTAL",
            width: 20,
            style: SunmiTextStyle(align: SunmiPrintAlign.LEFT),
          ),
          SunmiColumn(
            text: "${total.toStringAsFixed(2)} €",
            width: 12,
            style: SunmiTextStyle(align: SunmiPrintAlign.RIGHT),
          ),
        ],
      );

      await SunmiPrinter.lineWrap(1);

      // QR Code
      await SunmiPrinter.printQRCode(
        "https://example.com/paiement",
        style: SunmiQrcodeStyle(
          qrcodeSize: 6,
          errorLevel: SunmiQrcodeLevel.LEVEL_H,
        ),
      );

      await SunmiPrinter.lineWrap(2);

      // Message de remerciement
      await SunmiPrinter.printText(
        "Merci pour votre visite !",
        style: SunmiTextStyle(
          bold: false,
          align: SunmiPrintAlign.CENTER,
          fontSize: 28,
        ),
      );

      await SunmiPrinter.lineWrap(3);

      // Coupe papier
      await SunmiPrinter.cutPaper();
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Erreur impression: $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      bottomNavigationBar: Padding(
        padding: EdgeInsetsGeometry.all(16.0),
        child: ElevatedButton(
          onPressed: () => printReceipt(context),
          child: Text("Print"),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:bill_generator_app/models/bill.dart';

// 🔥 ADD THESE IMPORTS
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class BillDetailScreen extends StatelessWidget {
  final Bill bill;

  BillDetailScreen({required this.bill});

  Widget row(String title, String value, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(
              fontWeight: bold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: bold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }

  // 🧾 CREATE PDF
  Future<pw.Document> generatePdf() async {
    final pdf = pw.Document();

    // 🔤 SIMPLE NUMBER TO WORDS (BASIC)
    String numberToWords(int number) {
      if (number == 0) return "Zero";

      final units = [
        "",
        "One",
        "Two",
        "Three",
        "Four",
        "Five",
        "Six",
        "Seven",
        "Eight",
        "Nine",
      ];

      final teens = [
        "Ten",
        "Eleven",
        "Twelve",
        "Thirteen",
        "Fourteen",
        "Fifteen",
        "Sixteen",
        "Seventeen",
        "Eighteen",
        "Nineteen",
      ];

      final tens = [
        "",
        "",
        "Twenty",
        "Thirty",
        "Forty",
        "Fifty",
        "Sixty",
        "Seventy",
        "Eighty",
        "Ninety",
      ];

      String convert(int n) {
        if (n < 10) return units[n];
        if (n < 20) return teens[n - 10];
        if (n < 100) return "${tens[n ~/ 10]} ${units[n % 10]}";
        if (n < 1000) return "${units[n ~/ 100]} Hundred ${convert(n % 100)}";
        if (n < 100000)
          return "${convert(n ~/ 1000)} Thousand ${convert(n % 1000)}";
        if (n < 10000000)
          return "${convert(n ~/ 100000)} Lakh ${convert(n % 100000)}";
        return "${convert(n ~/ 10000000)} Crore ${convert(n % 10000000)}";
      }

      return convert(number).trim() + " Rupees Only";
    }

    final words = numberToWords(bill.total.toInt());

    // 🔹 HELPER ROW (LEFT LABEL, RIGHT VALUE)
    pw.Widget row(String left, String right, {bool bold = false}) {
      return pw.Padding(
        padding: const pw.EdgeInsets.symmetric(vertical: 2),
        child: pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(
              left,
              style: pw.TextStyle(
                fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
              ),
            ),
            pw.Text(
              right,
              style: pw.TextStyle(
                fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
              ),
            ),
          ],
        ),
      );
    }

    pdf.addPage(
      pw.Page(
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // 🏪 HEADER
              pw.Center(
                child: pw.Column(
                  children: [
                    pw.Text(
                      bill.shopName,
                      style: pw.TextStyle(
                        fontSize: 18,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.Text("Phone: ${bill.phone}"),
                    pw.Text("Email: ${bill.email}"),
                    pw.SizedBox(height: 10),
                    pw.Text(
                      "RETAIL INVOICE",
                      style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                    ),
                  ],
                ),
              ),

              pw.Divider(),

              // 👤 CUSTOMER
              pw.Text(
                "Bill To:",
                style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
              ),
              pw.Text(bill.customerName),
              pw.Text("Contact: ${bill.customerPhone}"),

              pw.SizedBox(height: 10),

              row("Invoice No:", bill.invoiceNo),
              row("Date:", bill.dateTime),

              pw.Divider(),

              // 📦 ITEM
              pw.Text(
                "Item Details",
                style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
              ),

              pw.SizedBox(height: 5),

              row("Item:", bill.itemName),
              row("Qty:", "${bill.quantity}"),
              row("Unit:", bill.unit),
              row("Price:", "Rs ${bill.price}"),
              row("Amount:", "Rs ${bill.total}", bold: true),

              pw.Divider(),

              // 💰 AMOUNT
              row("Sub Total:", "Rs ${bill.subTotal}"),
              row("Received:", "Rs ${bill.received}"),
              row("Balance:", "Rs ${bill.balance}", bold: true),

              pw.Divider(),

              // 📊 BALANCE
              row("Previous Balance:", "Rs ${bill.previousBalance}"),
              row("Current Balance:", "Rs ${bill.currentBalance}", bold: true),

              pw.SizedBox(height: 10),

              // 🔤 FIXED WORDS
              pw.Text("Amount in Words: $words"),

              pw.SizedBox(height: 20),

              pw.Center(child: pw.Text("Thanks for doing business with us!")),
            ],
          );
        },
      ),
    );

    return pdf;
  }

  // 🖨 PRINT
  void printBill() async {
    final pdf = await generatePdf();
    await Printing.layoutPdf(onLayout: (format) async => pdf.save());
  }

  // 💾 SAVE AS PDF
  void savePdf() async {
    final pdf = await generatePdf();
    await Printing.sharePdf(
      bytes: await pdf.save(),
      filename: "invoice_${bill.invoiceNo}.pdf",
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Invoice")),

      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Card(
          elevation: 5,
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 🏪 SHOP INFO
                Center(
                  child: Column(
                    children: [
                      Text(
                        bill.shopName,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text("Phone: ${bill.phone}"),
                      Text("Email: ${bill.email}"),
                      SizedBox(height: 10),
                      Text(
                        "RETAIL INVOICE",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),

                Divider(),

                // 👤 CUSTOMER
                Text(
                  "Bill To:",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                Text(bill.customerName),
                Text("Contact: ${bill.customerPhone}"),

                Divider(),

                // 📅 INVOICE INFO
                row("Invoice No", bill.invoiceNo),
                row("Date", bill.dateTime),

                Divider(),

                // 📦 ITEM
                Text(
                  "Item Details",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                SizedBox(height: 8),

                row("Item", bill.itemName),
                row("Quantity", bill.quantity.toString()),
                row("Unit", bill.unit),
                row("Price", "₹${bill.price}"),
                row("Amount", "₹${bill.total}", bold: true),

                Divider(),

                // 💰 AMOUNT
                Text(
                  "Amounts",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                row("Sub Total", "₹${bill.subTotal}"),
                row("Received", "₹${bill.received}"),
                row("Balance", "₹${bill.balance}", bold: true),

                Divider(),

                // 📊 BALANCE
                Text(
                  "Balance Info",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                row("Previous Balance", "₹${bill.previousBalance}"),
                row("Current Balance", "₹${bill.currentBalance}", bold: true),

                Divider(),

                Text(
                  "Amount in Words:",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(bill.amountInWords),

                SizedBox(height: 20),

                Center(
                  child: Column(
                    children: [
                      Text("Terms & Conditions"),
                      SizedBox(height: 5),
                      Text(
                        "Thanks for doing business with us!",
                        style: TextStyle(fontStyle: FontStyle.italic),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 20),

                // 🔥 NEW BUTTONS (INSIDE CONTENT)
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: printBill,
                        icon: Icon(Icons.print),
                        label: Text("Print"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Color(0xFF1565C0), // 🔵 premium blue
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),

                    SizedBox(width: 10),

                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: savePdf,
                        icon: Icon(Icons.picture_as_pdf),
                        label: Text("Save PDF"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Color(
                            0xFF2E7D32,
                          ), // 🟢 premium green
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 10),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

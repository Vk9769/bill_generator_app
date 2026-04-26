import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:bill_generator_app/models/bill.dart';
import '../services/storage_service.dart';
import 'package:intl/intl.dart';

class CreateBillScreen extends StatefulWidget {
  @override
  _CreateBillScreenState createState() => _CreateBillScreenState();
}

class _CreateBillScreenState extends State<CreateBillScreen> {
  final _formKey = GlobalKey<FormState>();

  // CONTROLLERS
  final itemController = TextEditingController();
  final qtyController = TextEditingController();
  final priceController = TextEditingController();
  final unitController = TextEditingController();

  final customerNameController = TextEditingController();
  final customerPhoneController = TextEditingController();

  final invoiceController = TextEditingController();
  final receivedController = TextEditingController();
  final previousBalanceController = TextEditingController();

  double total = 0;
  double balance = 0;
  double currentBalance = 0;

  // 🔢 CALCULATE
  void calculateTotal() {
    if (!_formKey.currentState!.validate()) return;

    final qty = int.parse(qtyController.text);
    final price = double.parse(priceController.text);
    final received = double.tryParse(receivedController.text) ?? 0;
    final previousBalance =
        double.tryParse(previousBalanceController.text) ?? 0;

    setState(() {
      total = qty * price;
      balance = total - received;
      currentBalance = previousBalance + balance;
    });
  }

  // 💾 SAVE
  void saveBill() async {
    if (!_formKey.currentState!.validate()) return;

    final now = DateTime.now();
    final formatted = DateFormat('dd-MM-yyyy HH:mm').format(now);

    Bill bill = Bill(
      shopName: "SKP",
      phone: "8320465031",
      email: "example@gmail.com",
      customerName: customerNameController.text.trim(),
      customerPhone: customerPhoneController.text.trim(),
      itemName: itemController.text.trim(),
      quantity: int.parse(qtyController.text),
      unit: unitController.text.trim(),
      price: double.parse(priceController.text),
      total: total,
      subTotal: total,
      received: double.tryParse(receivedController.text) ?? 0,
      balance: balance,
      previousBalance: double.tryParse(previousBalanceController.text) ?? 0,
      currentBalance: currentBalance,
      invoiceNo: invoiceController.text.trim(),
      dateTime: formatted,
      amountInWords: "Auto Generated",
    );

    await StorageService.saveBill(bill);
    Navigator.pop(context);
  }

  // 🔥 INPUT FIELD
  Widget input(
    String label,
    TextEditingController controller, {
    TextInputType type = TextInputType.text,
    String? Function(String?)? validator,
    List<TextInputFormatter>? formatters,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        keyboardType: type,
        inputFormatters: formatters,
        validator: validator,
        style: TextStyle(fontSize: 16),
        decoration: InputDecoration(
          filled: true,
          fillColor: Colors.white,
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }

  // 🧾 SECTION CARD
  Widget section(String title, List<Widget> children) {
    return Container(
      margin: EdgeInsets.only(bottom: 16),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.95),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 10),
          ...children,
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Create Invoice"), elevation: 0),

      // 🌈 GRADIENT BACKGROUND
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF00B4DB), Color(0xFF0083B0)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  // 👤 CUSTOMER
                  section("Customer Details", [
                    input(
                      "Customer Name",
                      customerNameController,
                      validator: (v) =>
                          v == null || v.isEmpty ? "Required" : null,
                    ),
                    input(
                      "Customer Phone",
                      customerPhoneController,
                      type: TextInputType.phone,
                      formatters: [FilteringTextInputFormatter.digitsOnly],
                      validator: (v) =>
                          v == null || v.length < 10 ? "Invalid phone" : null,
                    ),
                  ]),

                  // 📦 ITEM
                  section("Item Details", [
                    input(
                      "Item Name",
                      itemController,
                      validator: (v) =>
                          v == null || v.isEmpty ? "Required" : null,
                    ),
                    input(
                      "Quantity",
                      qtyController,
                      type: TextInputType.number,
                      formatters: [FilteringTextInputFormatter.digitsOnly],
                      validator: (v) => v == null || int.tryParse(v) == null
                          ? "Invalid"
                          : null,
                    ),
                    input(
                      "Unit",
                      unitController,
                      validator: (v) =>
                          v == null || v.isEmpty ? "Required" : null,
                    ),
                    input(
                      "Price",
                      priceController,
                      type: TextInputType.numberWithOptions(decimal: true),
                      formatters: [
                        FilteringTextInputFormatter.allow(
                          RegExp(r'^\d*\.?\d*'),
                        ),
                      ],
                      validator: (v) => v == null || double.tryParse(v) == null
                          ? "Invalid"
                          : null,
                    ),
                  ]),

                  // 📄 BILL INFO
                  section("Billing Info", [
                    input(
                      "Invoice No",
                      invoiceController,
                      validator: (v) =>
                          v == null || v.isEmpty ? "Required" : null,
                    ),
                    input(
                      "Received",
                      receivedController,
                      type: TextInputType.numberWithOptions(decimal: true),
                    ),
                    input(
                      "Previous Balance",
                      previousBalanceController,
                      type: TextInputType.numberWithOptions(decimal: true),
                    ),
                  ]),

                  SizedBox(height: 10),

                  // ⚡ CALCULATE BUTTON
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.symmetric(
                        horizontal: 40,
                        vertical: 14,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: calculateTotal,
                    child: Text("Calculate", style: TextStyle(fontSize: 16)),
                  ),

                  SizedBox(height: 15),

                  // 📊 RESULT CARD
                  Container(
                    padding: EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        Text(
                          "Total: ₹$total",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 5),
                        Text("Balance: ₹$balance"),
                        Text("Current Balance: ₹$currentBalance"),
                      ],
                    ),
                  ),

                  SizedBox(height: 20),

                  // 💾 SAVE BUTTON
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      padding: EdgeInsets.symmetric(
                        horizontal: 40,
                        vertical: 14,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: saveBill,
                    child: Text("Save Invoice", style: TextStyle(fontSize: 16)),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

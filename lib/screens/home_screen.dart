import 'package:flutter/material.dart';
import 'package:bill_generator_app/models/bill.dart';
import 'package:bill_generator_app/services/storage_service.dart';
import 'package:bill_generator_app/screens/create_bill_screen.dart';
import 'package:bill_generator_app/screens/bill_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Bill> bills = [];

  @override
  void initState() {
    super.initState();
    loadBills();
  }

  void loadBills() async {
    bills = await StorageService.getBills();
    setState(() {});
  }

  Widget billCard(Bill bill) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(
          colors: [Colors.white, Color(0xFFF8F9FA)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),

        // 👤 CUSTOMER NAME
        title: Text(
          bill.customerName.isEmpty ? "No Name" : bill.customerName,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 16,
            color: Colors.black87,
          ),
        ),

        // 📄 DETAILS
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Invoice: ${bill.invoiceNo}",
                style: TextStyle(color: Colors.grey[700], fontSize: 13),
              ),
              SizedBox(height: 2),
              Text(
                "Date: ${bill.dateTime}",
                style: TextStyle(color: Colors.grey[500], fontSize: 12),
              ),
            ],
          ),
        ),

        // 💰 TOTAL
        trailing: Container(
          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.green.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            "₹${bill.total}",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 15,
              color: Colors.green[700],
            ),
          ),
        ),

        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => BillDetailScreen(bill: bill)),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF4F6F8),

      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        title: Text(
          "Invoices",
          style: TextStyle(color: Colors.black87, fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
        iconTheme: IconThemeData(color: Colors.black87),
      ),

      body: bills.isEmpty
          ? Center(
              child: Text(
                "No Bills Yet",
                style: TextStyle(fontSize: 16, color: Colors.grey[600]),
              ),
            )
          : ListView.builder(
              padding: EdgeInsets.only(top: 8, bottom: 80),
              itemCount: bills.length,
              itemBuilder: (context, index) {
                return billCard(bills[index]);
              },
            ),

      floatingActionButton: FloatingActionButton(
        elevation: 6,
        backgroundColor: Colors.black,
        child: Icon(Icons.add, color: Colors.white),
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => CreateBillScreen()),
          );
          loadBills();
        },
      ),
    );
  }
}

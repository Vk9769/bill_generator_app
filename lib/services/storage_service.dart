import 'package:hive/hive.dart';
import 'package:bill_generator_app/models/bill.dart';

class StorageService {
  static const String boxName = "billsBox";

  static Box? _box;

  // 🔓 Open box once
  static Future<Box> _openBox() async {
    if (_box != null && _box!.isOpen) return _box!;
    _box = await Hive.openBox(boxName);
    return _box!;
  }

  // 💾 Save Bill
  static Future<void> saveBill(Bill bill) async {
    final box = await _openBox();
    await box.add(bill.toMap());
  }

  // 📄 Get All Bills
  static Future<List<Bill>> getBills() async {
    final box = await _openBox();

    return box.values
        .map((e) => Bill.fromMap(Map<String, dynamic>.from(e)))
        .toList()
        .reversed // latest first 🔥
        .toList();
  }

  // ❌ Delete Single Bill
  static Future<void> deleteBill(int index) async {
    final box = await _openBox();
    await box.deleteAt(index);
  }

  // 🧹 Clear All Bills
  static Future<void> clearAll() async {
    final box = await _openBox();
    await box.clear();
  }
}

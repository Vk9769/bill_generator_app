class Bill {
  String shopName;
  String phone;
  String email;

  String customerName;
  String customerPhone;

  String itemName;
  int quantity;
  String unit;
  double price;
  double total;

  double subTotal;
  double received;
  double balance;
  double previousBalance;
  double currentBalance;

  String invoiceNo;
  String dateTime;
  String amountInWords;

  Bill({
    required this.shopName,
    required this.phone,
    required this.email,
    required this.customerName,
    required this.customerPhone,
    required this.itemName,
    required this.quantity,
    required this.unit,
    required this.price,
    required this.total,
    required this.subTotal,
    required this.received,
    required this.balance,
    required this.previousBalance,
    required this.currentBalance,
    required this.invoiceNo,
    required this.dateTime,
    required this.amountInWords,
  });

  Map<String, dynamic> toMap() => {
    'shopName': shopName,
    'phone': phone,
    'email': email,
    'customerName': customerName,
    'customerPhone': customerPhone,
    'itemName': itemName,
    'quantity': quantity,
    'unit': unit,
    'price': price,
    'total': total,
    'subTotal': subTotal,
    'received': received,
    'balance': balance,
    'previousBalance': previousBalance,
    'currentBalance': currentBalance,
    'invoiceNo': invoiceNo,
    'dateTime': dateTime,
    'amountInWords': amountInWords,
  };

  factory Bill.fromMap(Map<String, dynamic> map) => Bill(
    shopName: map['shopName'],
    phone: map['phone'],
    email: map['email'],
    customerName: map['customerName'],
    customerPhone: map['customerPhone'],
    itemName: map['itemName'],
    quantity: map['quantity'],
    unit: map['unit'],
    price: map['price'],
    total: map['total'],
    subTotal: map['subTotal'],
    received: map['received'],
    balance: map['balance'],
    previousBalance: map['previousBalance'],
    currentBalance: map['currentBalance'],
    invoiceNo: map['invoiceNo'],
    dateTime: map['dateTime'],
    amountInWords: map['amountInWords'],
  );
}

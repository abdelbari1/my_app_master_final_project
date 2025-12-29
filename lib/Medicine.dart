import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert' as convert;

const String baseURL = 'aabbdd.atwebpages.com';

class Medicine {
  String name;
  int quantity;
  String API;
  double dose;
  String frequency;
  String expiryDate;
  String img;
  double price;

  static List<Medicine> medicines = [];
  static List<Medicine> recList = [];

  Medicine({
    required this.name,
    required this.API,
    required this.quantity,
    required this.dose,
    required this.frequency,
    required this.expiryDate,
    required this.img,
    required this.price,
  });

  static void updateMedicines(Function(bool) f) async {
    try {
      medicines.clear();
      final url = Uri.http(baseURL, 'getMedicine.php');
      final response = await http.get(url).timeout(const Duration(seconds: 5));
      if (response.statusCode == 200) {
        final jsonResponse = convert.jsonDecode(response.body);

        for (var row in jsonResponse) {
          Medicine m = Medicine(
            name: row['name'],
            quantity: int.parse(row['quantity']),
            API: row['API'],
            dose: double.parse(row['dose']),
            frequency: row['frequency'],
            expiryDate: row['expiry_date'],
            img: row['image'],
            price: double.parse(row['price'] ?? '0'), // Parse price from response
          );
          medicines.add(m);
        }

        f(true);
      } else {
        f(false);
      }
    } catch (e) {
      f(false);
    }
  }

  String displayInfo() {
    return ' Name : {$name}  , quantity : {$quantity} , API :{$API} ,'
        '  dose : {$dose}  , frequency : {$frequency}  , expiryDate : {$expiryDate}  , price : \$${price.toStringAsFixed(2)}';
  }

  bool CheckAvailability() {
    return !(quantity == 0);
  }

  static List<Medicine> RecList(Medicine m) {
    recList.clear();
    medicines.forEach((medicine) {
      if (medicine.API == m.API && medicine.name != m.name) {
        recList.add(medicine);
      }
    });
    return recList;
  }
}
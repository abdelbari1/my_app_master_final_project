import 'package:flutter/material.dart';
import 'package:my_application2/medicineCategoryScreen.dart';
import 'Medicine.dart';
import 'package:http/http.dart' as http;
import 'package:my_application2/globals.dart' as globals;

class CartPage extends StatefulWidget {
  final List<Medicine> cartItems;

  CartPage({Key? key, required this.cartItems}) : super(key: key);

  @override
  _CartPageState createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  final String _baseUrl = 'http://aabbdd.atwebpages.com/selection.php';
  final username = globals.username;

  double get totalPrice {
    return widget.cartItems.fold(0, (sum, item) => sum + item.price);
  }

  Future<void> _saveItem(Medicine item) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl?items=${item.name}&username=${username}'),
      );

      if (response.statusCode == 200) {
        setState(() {
          widget.cartItems.remove(item);
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${item.name} Purchase successfully!')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(
                  'Failed to save ${item.name}: ${response.reasonPhrase}')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error saving ${item.name}: $e')),
      );
    }
  }

  Future<void> _saveCart() async {
    for (var item in widget.cartItems) {
      await _saveItem(item);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Your Cart'),
      ),
      body: Column(
        children: [
          Expanded(
            child: widget.cartItems.isEmpty
                ? const Center(child: Text('Your cart is empty.'))
                : ListView.builder(
              itemCount: widget.cartItems.length,
              itemBuilder: (context, index) {
                final item = widget.cartItems[index];
                return Card(
                  child: ListTile(
                    leading: const Icon(Icons.medication),
                    title: Text(item.name),
                    subtitle: Text(
                      'Dose: ${item.dose}mg\nFrequency: ${item.frequency}\nExpiry Date: ${item.expiryDate}\nPrice: \$${item.price.toStringAsFixed(2)}',
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete),
                      onPressed: () {
                        setState(() {
                          widget.cartItems.removeAt(index);
                        });
                      },
                    ),
                  ),
                );
              },
            ),
          ),
          if (widget.cartItems.isNotEmpty)
            Container(
              padding: const EdgeInsets.all(16.0),
              decoration: BoxDecoration(
                color: Colors.grey[200],
                border: Border(top: BorderSide(color: Colors.grey[400]!)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Total:',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    '\$${totalPrice.toStringAsFixed(2)}',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.green[700],
                    ),
                  ),
                ],
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: ElevatedButton(
              onPressed: _saveCart,
              child: const Text('CheckOut'),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: ElevatedButton(
              onPressed: () {
                Navigator.of(context).popUntil(
                      (route) => route.settings.name == 'MedicineCategoryScreen',
                );
              },
              child: const Text('Go to Medicine Category'),
            ),
          ),
        ],
      ),
    );
  }
}
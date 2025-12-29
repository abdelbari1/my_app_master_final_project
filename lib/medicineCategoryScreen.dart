import 'package:flutter/material.dart';
import 'Medicine.dart';
import 'RecPage.dart';
import 'CartPage.dart';

class MedicineCategoryScreen extends StatefulWidget {
  @override
  _MedicineCategoryScreenState createState() => _MedicineCategoryScreenState();
}

class _MedicineCategoryScreenState extends State<MedicineCategoryScreen> {
  List<Medicine> medicines = [];
  List<Medicine> cardItems = [];

  @override
  void initState() {
    super.initState();
    updateMedicineList();
  }

  void updateMedicineList() {
    Medicine.updateMedicines((bool success) {
      if (success) {
        setState(() {
          medicines = Medicine.medicines;
        });
      } else {}
    });
  }

  void addToCart(Medicine medicine) {
    setState(() {
      cardItems.add(medicine);
    });
  }

  @override
  Widget build(BuildContext context) {
    final List<MedicineCategory> categories = medicines.map((medicine) {
      return MedicineCategory(
        medicine: medicine,
        name: medicine.name,
        imagePath: medicine.img,
      );
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Medicine Categories'),
        actions: [
          Stack(
            children: [
              IconButton(
                icon: Icon(Icons.shopping_cart),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => CartPage(cartItems: cardItems),
                    ),
                  );
                },
              ),
              if (cardItems.isNotEmpty)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    padding: EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    constraints: BoxConstraints(
                      minWidth: 18,
                      minHeight: 18,
                    ),
                    child: Text(
                      '${cardItems.length}',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
      body: GridView.count(
        crossAxisCount: 2,
        children: categories.map((category) {
          return GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => MedicineCategoryDetailsScreen(
                    category: category,
                    cardItems: cardItems,
                    addToCart: addToCart,
                  ),
                ),
              );
            },
            child: Card(
              color: Colors.white,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset(
                    category.imagePath,
                    width: 110,
                    height: 110,
                  ),
                  Text(category.name),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class MedicineCategory {
  final String name;
  final String imagePath;
  final Medicine medicine;

  MedicineCategory({
    required this.name,
    required this.imagePath,
    required this.medicine,
  });
}

class MedicineCategoryDetailsScreen extends StatelessWidget {
  final MedicineCategory category;
  final List<Medicine> cardItems;
  final Function(Medicine) addToCart;

  const MedicineCategoryDetailsScreen({
    Key? key,
    required this.category,
    required this.cardItems,
    required this.addToCart,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(category.name),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              category.imagePath,
              width: 150,
              height: 150,
            ),
            SizedBox(height: 20),
            Text(
              'Price: \$${category.medicine.price.toStringAsFixed(2)}',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.green[700],
              ),
            ),
            SizedBox(height: 10),
            Text(
              'Dose: ${category.medicine.dose}mg',
              style: TextStyle(fontSize: 16),
            ),
            Text(
              'Frequency: ${category.medicine.frequency}',
              style: TextStyle(fontSize: 16),
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                if (category.medicine.CheckAvailability()) {
                  addToCart(category.medicine);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('${category.medicine.name} added to cart! Price: \$${category.medicine.price.toStringAsFixed(2)}'),
                      duration: Duration(seconds: 2),
                      backgroundColor: Colors.green,
                    ),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('${category.medicine.name} is out of stock!'),
                      duration: Duration(seconds: 2),
                      backgroundColor: Colors.red,
                      action: SnackBarAction(
                        label: 'See Alternatives',
                        textColor: Colors.white,
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => RecPage(
                                m: category.medicine,
                                cartItems: cardItems,
                                addToCart: addToCart,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10.0),
                ),
              ),
              child: const Text(
                'Add to cart',
                style: TextStyle(
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
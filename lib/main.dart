import 'package:flutter/material.dart';
import 'package:my_application2/LoginPage.dart';
import 'medicineCategoryScreen.dart';
import 'package:my_application2/RegistrationPage.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
        title: 'OnlinePharmacyApp',
        debugShowCheckedModeBanner: false,
        home: LoginPage());
  }
}

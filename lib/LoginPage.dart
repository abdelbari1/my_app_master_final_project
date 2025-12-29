import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:my_application2/history.dart';
import 'package:my_application2/medicineCategoryScreen.dart';
import 'package:my_application2/RegistrationPage.dart';
import 'package:my_application2/globals.dart' as globals;

class LoginPage extends StatefulWidget {
  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _UsernameController = TextEditingController();
  final TextEditingController _PasswordController = TextEditingController();
  final String _baseUrl = 'http://alicsci410.atwebpages.com/login2.php';
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  String _usernameError = '';
  
  @override
  void dispose() {
    _UsernameController.dispose();
    _PasswordController.dispose();
    super.dispose();
  }

  void _sendLoginData() async {
    if (_formKey.currentState!.validate()) {
      String username = _UsernameController.text;
      String password = _PasswordController.text;

      try {
        final response = await http.get(
          Uri.parse('$_baseUrl?username=$username&password=$password'),
        );

        if (response.statusCode == 200) {
          String message = response.body;
          setState(() {
            if (message.contains('Login successful')) {
              globals.username = username;
              _usernameError = '';

              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => MedicineCategoryScreen(),
                  settings: RouteSettings(name: 'MedicineCategoryScreen'),
                ),
              );
            } else {
              _usernameError =
                  'User not found, please go to the registration page';
            }
          });
        } else {
          setState(() {
            _usernameError = 'Server error';
          });
        }
      } catch (e) {
        setState(() {
          _usernameError = 'Incorrect username or password';
        });
      }
    } else {
      setState(() {
        _usernameError = 'Please fill out all fields.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Login'),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Text(
                  'Login',
                  style: TextStyle(
                    fontSize: 24.0,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 20),
                TextFormField(
                  controller: _UsernameController,
                  decoration: InputDecoration(
                    labelText: 'Username',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.person),
                  ),
                  validator: (value) {
                    if (value!.isEmpty) {
                      return 'Please enter your username';
                    }
                    return null;
                  },
                ),
                SizedBox(height: 10),
                TextFormField(
                  controller: _PasswordController,
                  decoration: InputDecoration(
                    labelText: 'Password',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.lock),
                  ),
                  obscureText: true,
                  validator: (value) {
                    if (value!.isEmpty) {
                      return 'Please enter your password';
                    }
                    return null;
                  },
                ),
                Text(
                  _usernameError,
                  style: TextStyle(
                    color: Colors.red,
                    fontSize: 12.0,
                  ),
                ),
                SizedBox(height: 50),
                ElevatedButton(
                  onPressed: _sendLoginData,
                  child: Text('Login'),
                  style: ElevatedButton.styleFrom(
                    padding: EdgeInsets.symmetric(vertical: 15.0),
                  ),
                ),
                // SizedBox(height: 20),
                // ElevatedButton(
                //   onPressed: () {
                //     Navigator.push(
                //       context,
                //       MaterialPageRoute(builder: (context) => HistoryPage()),
                //     );
                //   },
                //   child: Text('show history'),
                //   style: ElevatedButton.styleFrom(
                //     padding: EdgeInsets.symmetric(vertical: 15.0),
                //     textStyle: TextStyle(fontSize: 16.0),
                //   ),
                // ),
                SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => RegistrationPage()),
                    );
                  },
                  child: Text('Go to Registration Page'),
                  style: ElevatedButton.styleFrom(
                    padding: EdgeInsets.symmetric(vertical: 15.0),
                    textStyle: TextStyle(fontSize: 16.0),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

void main() {
  runApp(MaterialApp(
    home: LoginPage(),
  ));
}

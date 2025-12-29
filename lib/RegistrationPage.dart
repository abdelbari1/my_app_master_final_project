import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class RegistrationPage extends StatefulWidget {
  @override
  _RegistrationPageState createState() => _RegistrationPageState();
}

class _RegistrationPageState extends State<RegistrationPage> {
  final TextEditingController _UsernameController = TextEditingController();
  final TextEditingController _PasswordController = TextEditingController();
  final String _baseUrl = 'http://alicsci410.atwebpages.com/login.php';
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  String _usernameError = '';

  @override
  void dispose() {
    _UsernameController.dispose();
    _PasswordController.dispose();
    super.dispose();
  }

  void _sendData() async {
    if (_formKey.currentState!.validate()) {
      String username = _UsernameController.text;
      String password = _PasswordController.text;

      try {
        final response = await http.get(
          Uri.parse('$_baseUrl?username=$username&password=$password'),
        );

        if (response.statusCode == 200) {
          var responseBody = response.body;

          if (responseBody.contains('Username already exists')) {
            setState(() {
              _usernameError =
                  'Username already exists. Please choose a different one.';
            });
          } else if (responseBody
              .contains('Username and password are required!')) {
            setState(() {
              _usernameError = 'Username and password are required!';
            });
          } else {
            // Successfully registered
            print('Response from server: $responseBody');
            setState(() {
              _usernameError = '';
            });
          }
        } else {
          print('Error: ${response.statusCode}');
        }
      } catch (e) {
        print('Error: $e');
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
        title: Text('Register'),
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
                  'Create Account',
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
                  onPressed: _sendData,
                  child: Text('Register'),
                  style: ElevatedButton.styleFrom(
                    padding: EdgeInsets.symmetric(vertical: 15.0),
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

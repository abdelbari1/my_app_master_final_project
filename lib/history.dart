import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert' as convert;

const String baseURL = 'aabbdd.atwebpages.com';

class History {
  final String _name;
  final String _medicine;

  History(this._name, this._medicine);

  @override
  String toString() {
    return 'Prescription: $_medicine';
  }
}

Map<String, List<History>> _history = {};

void updateHistory(Function(bool) f) async {
  try {
    _history.clear();
    final url = Uri.http(baseURL, 'history.php');
    final response = await http.get(url).timeout(const Duration(seconds: 5));
    if (response.statusCode == 200) {
      final jsonResponse = convert.jsonDecode(response.body);
      for (var row in jsonResponse) {
        History h = History(row['username'], row['medicine']);
        if (!_history.containsKey(h._name)) {
          _history[h._name] = [];
        }
        _history[h._name]!.add(h);
        f(true);
      }
    } else {
      f(false);
    }
  } catch (e) {
    f(false);
  }
}

class HistoryPage extends StatefulWidget {
  @override
  _HistoryPageState createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  @override
  void initState() {
    super.initState();
    updateHistory((success) {
      if (success) {
        setState(() {});
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load history.')),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('History'),
      ),
      body: _history.isEmpty
          ? const Center(child: Text('No history available.'))
          : ListView.builder(
              itemCount: _history.keys.length,
              itemBuilder: (context, index) {
                final name = _history.keys.elementAt(index);
                final historyItems = _history[name]!;
                return Card(
                  child: ListTile(
                    title: Text('Patient: $name'),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: historyItems
                          .map((historyItem) => Text(historyItem.toString()))
                          .toList(),
                    ),
                  ),
                );
              },
            ),
    );
  }
}

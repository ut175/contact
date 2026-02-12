import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class Dialer extends StatefulWidget {
  const Dialer({super.key});

  @override
  _DialerState createState() => _DialerState();
}

class _DialerState extends State<Dialer> {
  String _dialedNumber = '';

  void _addDigit(String digit) {
    setState(() {
      _dialedNumber += digit;
    });
  }

  void _deleteLastDigit() {
    if (_dialedNumber.isNotEmpty) {
      setState(() {
        _dialedNumber = _dialedNumber.substring(0, _dialedNumber.length - 1);
      });
    }
  }

  Future<void> _makeCall() async {
    if (_dialedNumber.isNotEmpty) {
      final Uri uri = Uri(scheme: 'tel', path: _dialedNumber);
      if (!await launchUrl(uri)) {
        throw Exception('Could not launch dialer');
      }
    }
  }

  // 🔹 Add the _keypadButton function here
  Widget _keypadButton(String digit) {
    return InkWell(
      onTap: () => _addDigit(digit),
      child: Text(
        digit,
        style: const TextStyle(fontSize: 20),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dialer'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          children: <Widget>[
            // Display dialed number

            Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(16.0),
                    child: Text(
                      _dialedNumber,
                      style: const TextStyle(
                          fontSize: 24, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                ElevatedButton(
                  onPressed: _deleteLastDigit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red, // Optional styling
                  ),
                  child: const Icon(Icons.backspace, size: 24),
                ),
              ],
            ),

            // Keypad
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: GridView.builder(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      childAspectRatio: 1.5,
                    ),
                    itemCount: 14, // Including * and #
                    itemBuilder: (context, index) {
                      if (index < 9) {
                        return _keypadButton((index + 1).toString());
                      } else if (index == 9) {
                        return _keypadButton('0');
                      } else if (index == 10) {
                        return _keypadButton('*');
                      } else if (index == 11) {
                        return _keypadButton('#');
                      } else if (index == 12) {
                        return ElevatedButton(
                          onPressed: _makeCall,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green, // Optional styling
                          ),
                          child: const Text('Call',
                              style: TextStyle(fontSize: 18)),
                        );
                      }
                      return null;
                    }),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

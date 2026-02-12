
import 'package:flutter/material.dart';

void selectItem(BuildContext context, name, String phoneNumber) {
  showDialog(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        title: const Text('Select All'),
        content: Text('Name: $name\nPhone Number: $phoneNumber'),
        actions: <Widget>[
          TextButton(
            child: const Text('OK'),
            onPressed: () {
              Navigator.of(context).pop();
            },
          ),
        ],
      );
    },
  );
}
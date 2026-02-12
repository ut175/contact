import 'dart:convert';

import 'package:contact/contacts.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AddContactProvider extends ChangeNotifier {
  final List<Contacts> _contacts = [];

  List<Contacts> get contacts => _contacts;

  set contacts(List<Contacts> contacts) {
    contacts = contacts;
    notifyListeners(); // Notify widgets to update the UI
  }

  Future<void> addToLocalStorage(List<Contacts> contact) async {
    final localConnect = await SharedPreferences.getInstance();
    List<String> contactList =
        _contacts.map((contact) => jsonEncode(contact.toJson())).toList();

    await localConnect.setString('contact', contactList as String);
  }

  void addContacts(Contacts contact) {
    _contacts.add(contact);
    notifyListeners(); // Notify widgets to update the UI
    addToLocalStorage(contact as List<Contacts>);
  }

  void removeContact(selectedContact) {}
}

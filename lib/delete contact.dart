import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:contact/providers/addcontact_provider.dart';
import 'package:contact/contacts.dart';

void deleteContact(BuildContext context, Contacts contact) {
  context.read<AddContactProvider>().removeContact(contact);
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text('${contact.name} deleted')),
  );
}

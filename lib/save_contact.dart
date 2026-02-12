import 'package:contact/contacts.dart';
import 'package:contact/providers/addcontact_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

void saveContact(
    BuildContext context, String name, String phoneNumber, String email,
  ) {
  if (name.isEmpty || phoneNumber.isEmpty || email.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('All fields are required!')),
    );
    return;
  }

  // Create a Contacts object
  Contacts newContact =
      Contacts(name: name, phonenumber: phoneNumber, email: email, imageUrl: '');

  // Save the contact to the provider
  context.read<AddContactProvider>().addContacts(newContact);

  // Display a success message
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(content: Text('Contact saved successfully!')),
  );
}

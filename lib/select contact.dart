import 'package:flutter/material.dart';
import 'package:contact/contacts.dart';

class SelectContactScreen extends StatefulWidget {
  final List<Contacts> contacts;
  final Function(List<Contacts>) onSelect; // Allow multiple selection

  const SelectContactScreen(
      {super.key, required this.contacts, required this.onSelect});

  @override
  State<SelectContactScreen> createState() => _SelectContactScreenState();
}

class _SelectContactScreenState extends State<SelectContactScreen> {
  final Set<Contacts> _selectedContacts = {}; // Stores selected contacts

  void _toggleSelection(Contacts contact) {
    setState(() {
      if (_selectedContacts.contains(contact)) {
        _selectedContacts.remove(contact); // Deselect if already selected
      } else {
        _selectedContacts.add(contact); // Select if not selected
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Select Contacts'),
        actions: [
          IconButton(
            icon: const Icon(Icons.check),
            onPressed: () {
              widget.onSelect(_selectedContacts.toList());
              Navigator.pop(context);
            },
          ),
        ],
      ),
      body: ListView.builder(
        itemCount: widget.contacts.length,
        itemBuilder: (context, index) {
          final contact = widget.contacts[index];
          final isSelected = _selectedContacts.contains(contact);

          return ListTile(
            title: Text(contact.name),
            subtitle: Text(contact.phonenumber),
            onLongPress: () =>
                _toggleSelection(contact), // Toggle selection on long press
            selected: isSelected,
            trailing: isSelected
                ? const Icon(Icons.check_circle,
                    color: Colors.green) // Mark selected
                : const Icon(Icons.radio_button_unchecked),
          );
        },
      ),
    );
  }
}

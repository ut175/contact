import 'dart:convert';
import 'package:contact/contacts.dart';
import 'package:contact/add_contact.dart';
import 'package:contact/contact_detail.dart';
import 'package:contact/dialer.dart';
import 'package:contact/providers/addcontact_provider.dart';
import 'package:contact/select%20all%20.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'dart:async';

class ContactsList extends StatefulWidget {
  const ContactsList({super.key, this.data});
  final dynamic data;

  @override
  State<ContactsList> createState() => _ContactsListState();
}

class _ContactsListState extends State<ContactsList> {
  late dynamic selectedContact;
  final TextEditingController _searchController = TextEditingController();
  final List<Contacts> _selectedContacts = []; // Add this line
  Future<void> getContacts(dynamic localConnect) async {
    final SharedPreferences pref = await SharedPreferences.getInstance();
    List<String>? localContact = pref.getStringList('contacts') ?? [];
    List<Contacts> appContact = localConnect
        .map((contact) => Contacts.fromJson(jsonDecode(contact)))
        .toList();
    context.read<AddContactProvider>().contacts = appContact.cast<Contacts>();
  }

  List<Contacts> filteredContacts = [];

  Timer? _debounce;

  void _filterContacts(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      setState(() {
        if (query.isEmpty) {
          filteredContacts = context.read<AddContactProvider>().contacts;
        } else {
          final allContacts = context.read<AddContactProvider>().contacts;
          filteredContacts = allContacts.where((contact) {
            final nameLower = contact.name.toLowerCase();
            final queryLower = query.toLowerCase();
            return nameLower.contains(queryLower);
          }).toList();
        }
      });
    });
  }

  Future<void> _launchURL(String url) async {
    final Uri uri = Uri.parse(url);
    if (!await launchUrl(uri)) {
      throw Exception('Could not launch $url');
    }
  }

  void _sendEmail(String email) async {
    final Uri emailUri = Uri(
      scheme: 'mailto',
      path: email,
    );

    if (!await launchUrl(emailUri)) {
      throw Exception('Could not launch email client');
    }
  }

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
  void initState() {
    super.initState();
    filteredContacts = context.read<AddContactProvider>().contacts;
    getContacts(context.read<AddContactProvider>().contacts);
    selectedContact = widget.data;
  }

  Future<void> fetchContacts() async {
    final SharedPreferences pref = await SharedPreferences.getInstance();
    List<String>? localContact = pref.getStringList('contacts') ?? [];
    List appContact = localContact
        .map((contact) => Contacts.fromJson(jsonDecode(contact)))
        .toList();
    context.read<AddContactProvider>().contacts = appContact.cast<Contacts>();
    setState(() {
      filteredContacts = appContact.cast<Contacts>();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          title: const Text('Contact List'),
          actions: [
            PopupMenuButton(
              itemBuilder: (context) => [
                const PopupMenuItem(value: 'E-mail', child: Text('E-mail')),
                const PopupMenuItem(
                    value: 'Select item', child: Text('Seletct item')),
                const PopupMenuItem(value: 'Delete', child: Text('Delete')),
                const PopupMenuItem(value: 'Share', child: Text('Share')),
              ],
              onSelected: (value) async {
                if (value == 'E-mail') {
                  String email = selectedContact.phoneNumber;
                  await _launchURL('E-mail:$email');
                } else if (value == 'share') {
                  Share.share(
                      'Contact:${selectedContact.name}, Phone: ${selectedContact.phonenumber}');
                } else if (value == 'delete') {
                  context
                      .read<AddContactProvider>()
                      .removeContact(selectedContact);
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                      content: Text('${selectedContact.name}deleted')));
                } else if (value == 'select all') {
                  selectItem(context, selectedContact.name,
                      selectedContact.phonenumber);
                  selectItem(context, selectedContact.name,
                      selectedContact.phoneNumber);
                }
              },
              icon: const Icon(Icons.more_vert_rounded),
            )
          ],
          elevation: 5,
          centerTitle: true,
        ),
        body: Padding(
          padding: const EdgeInsets.only(top: 9.0),
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(left: 8.0),
                      child: Icon(Icons.search),
                    ),
                    Expanded(
                        child: TextField(
                      controller: _searchController,
                      onChanged: _filterContacts, // Call the method on input
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        hintText: 'Search',
                      ),
                    ))
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 8.0),
              child: Row(children: [
                InkWell(
                  onTap: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const AddContact(),
                      ),
                    );
                    // Refresh contacts after returning
                    setState(() {
                      filteredContacts =
                          context.read<AddContactProvider>().contacts;
                      _searchController.clear(); // Show all contacts
                    });
                  },
                  child: const Padding(
                    padding: EdgeInsets.all(8.0),
                    child: CircleAvatar(
                      radius: 15,
                      backgroundColor: Colors.black,
                      foregroundColor: Colors.white,
                      child: Icon(Icons.add),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                InkWell(
                  onTap: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const AddContact(),
                      ),
                    );
                    setState(() {
                      filteredContacts =
                          context.read<AddContactProvider>().contacts;
                      _searchController.clear();
                    });
                  },
                  child: const Text('Create new contact'),
                ),
              ]),
            ),
            const SizedBox(
              height: 4,
            ),
            Expanded(
                child: ListView.builder(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    itemCount: filteredContacts.length,
                    itemBuilder: (BuildContext context, index) {
                      final contact =
                          filteredContacts[index]; // Use filtered results
                      final isSelected = _selectedContacts.contains(contact);

                      return InkWell(
                          onTap: () {
                            setState(() {
                              selectedContact =
                                  contact; // Store the selected contact
                            });
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    DisplayContact(data: contact),
                              ),
                            );
                          },
                          onLongPress: () => _toggleSelection(
                              contact), // Toggle selection on long press
                          child: Container(
                            color: isSelected
                                ? Colors.green.withOpacity(0.1)
                                : null,
                            padding: const EdgeInsets.symmetric(vertical: 8.0),
                            child: Row(children: [
                              CircleAvatar(
                                radius: 30,
                                backgroundImage: const AssetImage(
                                    'android/assets/images/image.png'),
                                backgroundColor: Colors.grey[200],
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      contact.name,
                                      style: const TextStyle(fontSize: 20),
                                    ),
                                    Text(
                                      contact.phonenumber,
                                      style: const TextStyle(
                                          fontSize: 16, color: Colors.grey),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                onPressed: () async {
                                  String phoneNumber = contact.phonenumber;
                                  await _launchURL(
                                      'tel:$phoneNumber'); // Launch phone dialer
                                },
                                icon: const Icon(Icons.phone),
                              ),
                              InkWell(
                                onTap: () => _toggleSelection(contact),
                                child: Container(
                                    // ...existing code...
                                    ),
                              ),
                              if (isSelected)
                                const Icon(Icons.check_circle,
                                    color: Colors.green),
                            ]),
                          ));
                    })),
            Row(mainAxisAlignment: MainAxisAlignment.end, children: [
              const Spacer(), // Pushes the button to the right
              FloatingActionButton.extended(
                onPressed: () async {
                  final updatedContact = await Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const Dialer()),
                  );
                },
                label: const Text('Dialer'),
                icon: const Icon(Icons.dialpad_rounded),
              ),
            ])
          ]),
        ));
  }
}

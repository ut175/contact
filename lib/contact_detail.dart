import 'package:contact/edit_contact_screen.dart';
import 'package:contact/providers/addcontact_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

class DisplayContact extends StatefulWidget {
  final dynamic data;

  const DisplayContact({super.key, required this.data});

  @override
  _DisplayContactState createState() => _DisplayContactState();
}

class _DisplayContactState extends State<DisplayContact> {
  late dynamic selectedContact;
  Future<void> _launchURL(String url) async {
    final Uri uri = Uri.parse(url);
    if (!await launchUrl(uri)) {
      throw Exception('Could not launch $url');
    }
  }

  @override
  void initState() {
    super.initState();
    selectedContact = widget.data;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Contact Detail'),
        actions: [
          PopupMenuButton(
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'edit',
                child: Text('Edit Contact'),
              ),
              const PopupMenuItem(
                value: 'delete',
                child: Text('Delete Contact'),
              ),
              const PopupMenuItem(
                value: 'share',
                child: Text('Share Contact'),
              )
            ],
            onSelected: (value) async {
              if (value == 'edit') {
                final updatedContact = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => EditContactScreen(
                      data: widget.data,
                      contact: selectedContact,
                    ),
                  ),
                );

                if (updatedContact != null) {
                  setState(() {
                    selectedContact.name = updatedContact['name'];
                    selectedContact.phonenumber = updatedContact['phonenumber'];
                    selectedContact.email = updatedContact['email'];
                  });
                }
              } else if (value == 'delete') {
                context
                    .read<AddContactProvider>()
                    .removeContact(selectedContact);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('${selectedContact.name} deleted')),
                );
              } else if (value == 'share') {
                Share.share(
                  'Contact: ${selectedContact.name}, Phone: ${selectedContact.phonenumber}',
                );
              }
            },
            icon: const Icon(Icons.more_vert),
          )
        ],
        elevation: 5,
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          children: [
            const Padding(
                padding: EdgeInsets.only(top: 8.0),
                child:
                    Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  CircleAvatar(
                      radius: 40,
                      backgroundImage:
                          AssetImage('android/assets/images/image.png')),
                ])),
            const SizedBox(height: 40),
            Padding(
                padding: const EdgeInsets.all(8.0),
                child: Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Text(selectedContact.name,
                          style: const TextStyle(fontSize: 24))
                    ])),
            const SizedBox(height: 16),
            const Divider(),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  IconButton(
                    onPressed: () async {
                      String phoneNumber = selectedContact.phonenumber;
                      await _launchURL(
                          'tel:$phoneNumber'); // Launch phone dialer
                    },
                    icon: const Icon(Icons.phone),
                  ),
                  Text(
                    selectedContact.phonenumber,
                    style: const TextStyle(fontSize: 20),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () async {
                      final Uri smsUri = Uri(
                        scheme: 'sms',
                        path: selectedContact.phonenumber,
                      );
                      if (await canLaunchUrl(smsUri)) {
                        await launchUrl(smsUri);
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content: Text('Could not launch SMS app')),
                        );
                      }
                    },
                    icon: const Icon(Icons.message),
                  ),
                ],
              ),
            ),
            const Divider(),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Text(selectedContact.email,
                      style: const TextStyle(fontSize: 20)),
                ],
              ),
            ),
            const SizedBox(height: 100),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  FloatingActionButton.extended(
                    onPressed: () async {
                      final updatedContact = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => EditContactScreen(
                            data: widget.data,
                            contact: selectedContact,
                          ),
                        ),
                      );

                      if (updatedContact != null) {
                        setState(() {
                          selectedContact.name = updatedContact['name'];
                          selectedContact.phonenumber =
                              updatedContact['phonenumber'];
                          selectedContact.email = updatedContact['email'];
                        });
                      }
                    },
                    label: const Text('Edit'),
                    icon: const Icon(Icons.edit),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

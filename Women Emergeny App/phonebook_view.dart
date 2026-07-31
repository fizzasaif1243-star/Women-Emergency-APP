import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class PhoneBook extends StatefulWidget { // Ensure this class name is exact
  const PhoneBook({super.key});
  @override
  State<PhoneBook> createState() => _PhoneBookState();
}

class _PhoneBookState extends State<PhoneBook> {
  List<Contact> _userSelectedContacts = []; // Defined here to be in scope

  saveContacts() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    List<String> numbers = prefs.getStringList("numbers") ?? [];

    if (_userSelectedContacts.isNotEmpty) {
      for (Contact c in _userSelectedContacts) {
        String entity = c.phones.isNotEmpty
            ? "${c.displayName}***${refactorPhoneNumbers(c.phones.first.number)}"
            : "${c.displayName}***";
        if (!numbers.contains(entity)) numbers.add(entity);
      }

      prefs.setStringList("numbers", numbers);

      try {
        await FirebaseFirestore.instance.collection('emergency_contacts').add({
          'saved_contacts': numbers,
          'timestamp': FieldValue.serverTimestamp(),
        });
        Fluttertoast.showToast(msg: "List Saved & Synced to Cloud!");
        if (mounted) Navigator.pop(context); // Fixed context scope
      } catch (e) {
        debugPrint("Firebase Sync Error: $e");
      }
    } else {
      Fluttertoast.showToast(msg: "Please add at least one contact");
    }
  }

  String refactorPhoneNumbers(String number) => number.replaceAll(RegExp(r'\s+'), '');

  @override
  Widget build(BuildContext context) {
    // TODO: implement build
    throw UnimplementedError();
  }
}
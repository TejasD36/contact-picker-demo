import 'dart:io';

import 'package:contact_picker_demo/contacts_importer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_native_contact_picker/flutter_native_contact_picker.dart';
import 'package:flutter_native_contact_picker/model/contact.dart';

void main() {
  runApp(const ContactDemoApp());
}

class ContactDemoApp extends StatelessWidget {
  const ContactDemoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(debugShowCheckedModeBanner: false, home: ContactsImporter());
  }
}

class ContactDemoScreen extends StatefulWidget {
  @override
  State<ContactDemoScreen> createState() => _ContactDemoScreenState();
}

class _ContactDemoScreenState extends State<ContactDemoScreen> {
  final FlutterNativeContactPicker _picker = FlutterNativeContactPicker();

  String? _name;
  List<String>? _phones;
  String? _selectedPhone;

  // For multi-contact result (iOS)
  List<Contact>? _contacts;

  Future<void> _pickContact() async {
    try {
      final contact = await _picker.selectContact();
      setState(() {
        _name = contact?.fullName;
        _phones = contact?.phoneNumbers;
        _selectedPhone = null;
        _contacts = null;
      });
    } catch (e) {
      _showError(e);
    }
  }

  Future<void> _pickPhoneNumber() async {
    try {
      final contact = await _picker.selectPhoneNumber();
      setState(() {
        _name = contact?.fullName;
        _phones = contact?.phoneNumbers;
        _selectedPhone = contact?.selectedPhoneNumber;
        _contacts = null;
      });
    } catch (e) {
      _showError(e);
    }
  }

  /// NEW: Pick multiple contacts (iOS only)
  Future<void> _pickAllContacts() async {
    if (!Platform.isIOS) {
      // Android: plugin does not support multi-select
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Multi-select is supported only on iOS via this plugin.')));
      return;
    }

    try {
      final List<Contact>? contacts = await _picker.selectContacts();
      setState(() {
        _contacts = contacts;
        // Clear single-contact fields when multi selected
        _name = null;
        _phones = null;
        _selectedPhone = null;
      });
    } catch (e) {
      _showError(e);
    }
  }

  void _showError(Object e) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Contact pick error: $e')));
  }

  Widget _buildSingleContactView() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_name != null) ...[Text("Name: $_name", style: const TextStyle(fontSize: 18)), const SizedBox(height: 8)],
        if (_selectedPhone != null) Text("Selected Number: $_selectedPhone", style: const TextStyle(fontSize: 16)),
        const SizedBox(height: 8),
        if (_phones != null) ...[const Text("All Numbers:", style: TextStyle(fontSize: 16)), for (final p in _phones!) Text(p)],
      ],
    );
  }

  Widget _buildMultiContactView() {
    if (_contacts == null) return const SizedBox.shrink();
    if (_contacts!.isEmpty) return const Text('No contacts returned.');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Imported ${_contacts!.length} contacts', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        // List up to 100 for safety; you can change pagination later
        SizedBox(
          height: 300,
          child: ListView.builder(
            itemCount: _contacts!.length,
            itemBuilder: (context, index) {
              final c = _contacts![index];
              final name = c.fullName ?? '<no name>';
              final phones = c.phoneNumbers ?? <String>[];
              return ListTile(
                title: Text(name),
                subtitle: phones.isNotEmpty
                    ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: phones.map((p) => Text(p)).toList())
                    : const Text('No phone numbers'),
              );
            },
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Native Contact Picker Demo")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            ElevatedButton(onPressed: _pickContact, child: const Text("Select Contact")),
            const SizedBox(height: 8),
            ElevatedButton(onPressed: _pickPhoneNumber, child: const Text("Select Phone Number")),
            const SizedBox(height: 8),
            ElevatedButton(onPressed: _pickAllContacts, child: const Text("Select All Contacts (iOS only)")),
            const SizedBox(height: 20),
            if (_contacts != null) _buildMultiContactView() else _buildSingleContactView(),
          ],
        ),
      ),
    );
  }
}

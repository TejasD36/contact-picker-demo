import 'package:flutter/material.dart';
import 'package:flutter_contacts/flutter_contacts.dart';

class ContactsImporter extends StatefulWidget {
  const ContactsImporter({Key? key}) : super(key: key);

  @override
  State<ContactsImporter> createState() => _ContactsImporterState();
}

class _ContactsImporterState extends State<ContactsImporter> {
  bool _loading = false;
  List<Contact> _contacts = [];
  String? _error;

  Future<void> _requestAndLoadContacts() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      // Ask for permission. This shows the platform prompt.
      final granted = await FlutterContacts.requestPermission();
      if (!granted) {
        setState(() {
          _error = 'Contacts permission not granted.';
          _contacts = [];
          _loading = false;
        });
        return;
      }

      // Only request properties we need to reduce cost & surface area.
      final List<Contact> contacts = await FlutterContacts.getContacts(withProperties: true, withPhoto: false);

      setState(() {
        _contacts = contacts;
        _loading = false;
      });
    } catch (e, st) {
      setState(() {
        _error = 'Failed to load contacts: $e';
        _loading = false;
        _contacts = [];
      });
      debugPrint('Contacts load error: $e\n$st');
    }
  }

  Widget _buildContactTile(Contact c) {
    final displayName = c.displayName;
    final phones = c.phones.map((p) => p.number).toList();
    final subtitle = phones.isNotEmpty ? phones.join(', ') : 'No phone';
    return ListTile(
      title: Text(displayName),
      subtitle: Text(subtitle),
      onTap: () {
        // demo action: copy number or show details
        if (phones.isNotEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('First number: ${phones.first}')));
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Import Contacts (Demo)'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _loading ? null : _requestAndLoadContacts, tooltip: 'Refresh contacts'),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            const SizedBox(height: 8),
            Text('Import contacts to invite users or auto-fill phone numbers for orders.', style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              icon: const Icon(Icons.contact_page),
              label: const Text('Import contacts'),
              onPressed: _loading
                  ? null
                  : () async {
                      // Show a brief pre-permission rationale dialog
                      final proceed = await showDialog<bool>(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: const Text('Access contacts?'),
                          content: const Text(
                            'SMATON will read your contacts locally to let you invite friends and fill phone numbers faster. Contacts are not uploaded.',
                          ),
                          actions: [
                            TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Cancel')),
                            TextButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('Proceed')),
                          ],
                        ),
                      );

                      if (proceed == true) {
                        await _requestAndLoadContacts();
                      }
                    },
            ),
            const SizedBox(height: 12),
            if (_loading) const LinearProgressIndicator(),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(_error!, style: const TextStyle(color: Colors.red)),
              const SizedBox(height: 8),
            ],
            Expanded(
              child: _contacts.isEmpty && !_loading
                  ? const Center(child: Text('No contacts loaded.'))
                  : ListView.builder(
                      itemCount: _contacts.length,
                      itemBuilder: (context, index) {
                        return _buildContactTile(_contacts[index]);
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

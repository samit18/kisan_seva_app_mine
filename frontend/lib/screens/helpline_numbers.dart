import 'package:flutter/material.dart';

class HelplineNumbersScreen extends StatefulWidget {
  const HelplineNumbersScreen({Key? key}) : super(key: key);

  @override
  State<HelplineNumbersScreen> createState() => _HelplineNumbersScreenState();
}

class _HelplineNumbersScreenState extends State<HelplineNumbersScreen> {
  final List<Map<String, String>> helplines = [
    {
      'name': 'Kisan Call Centre (KCC)',
      'number': '1800-180-1551',
      'description': 'National level helpline for farmers.'
    },
    {
      'name': 'Fertilizer Helpline',
      'number': '1800-233-1551',
      'description': 'For queries regarding fertilizers.'
    },
    {
      'name': 'Agriculture Insurance',
      'number': '1800-180-4141',
      'description': 'Crop insurance support.'
    },
    {
      'name': 'Seed Helpline',
      'number': '1800-180-2345',
      'description': 'Seed-related queries.'
    },
    {
      'name': 'Market Information',
      'number': '1800-180-5678',
      'description': 'Crop price and market info.'
    },
    {
      'name': 'Plant Protection',
      'number': '1800-180-8910',
      'description': 'Pest and disease help.'
    },
    // Add more helpline numbers here
  ];

  List<Map<String, String>> filteredHelplines = [];

  @override
  void initState() {
    super.initState();
    filteredHelplines = helplines;
  }

  void _filterHelplines(String query) {
    final results = helplines.where((helpline) {
      final nameLower = helpline['name']!.toLowerCase();
      final descLower = helpline['description']!.toLowerCase();
      final searchLower = query.toLowerCase();
      return nameLower.contains(searchLower) || descLower.contains(searchLower);
    }).toList();

    setState(() {
      filteredHelplines = results;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Farmer Helpline Numbers'),
        centerTitle: true,
        backgroundColor: Colors.green.shade700,
        elevation: 2,
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: TextField(
              onChanged: _filterHelplines,
              decoration: InputDecoration(
                hintText: 'Search helpline...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.green.shade50,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(25.0),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          // Helpline list
          Expanded(
            child: filteredHelplines.isEmpty
                ? const Center(
                    child: Text(
                      'No helplines found!',
                      style: TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(8),
                    itemCount: filteredHelplines.length,
                    itemBuilder: (context, index) {
                      final helpline = filteredHelplines[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(vertical: 8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        elevation: 5,
                        shadowColor: Colors.green.shade100,
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [Colors.green.shade200, Colors.green.shade50],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 20, vertical: 12),
                            leading: CircleAvatar(
                              radius: 25,
                              backgroundColor: Colors.green.shade700,
                              child: const Icon(Icons.phone, color: Colors.white),
                            ),
                            title: Text(
                              helpline['name']!,
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                            subtitle: Text(
                              helpline['description']!,
                              style: const TextStyle(fontSize: 13),
                            ),
                            trailing: InkWell(
                              onTap: () {
                                // Call functionality placeholder
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                        'Calling ${helpline['number']}...'),
                                  ),
                                );
                              },
                              child: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Colors.green.shade700,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(Icons.call, color: Colors.white),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

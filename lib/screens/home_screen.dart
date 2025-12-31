import 'package:flutter/material.dart';
import '../screens/camera_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController searchController = TextEditingController();

  String? selectedValue;

  final Map<String, String> languages = {
    'English': 'en',
    'Hindi': 'hi',
    'Kannada': 'kn',
    'Tamil': 'ta',
    'Telugu': 'te',
    'Malayalam': 'ml',
    'Bengali': 'bn',
    'Gujarati': 'gu',
    'Marathi': 'mr',
    'Nepali': 'ne',
    'Sanskrit': 'sa',
    'Spanish': 'es',
    'French': 'fr',
    'German': 'de',
    'Chinese (Simplified)': 'zh-cn',
    'Japanese': 'ja',
    'Korean': 'ko',
    'Arabic': 'ar',
  };

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  List<String> get filteredLanguages {
    final q = searchController.text.trim().toLowerCase();
    if (q.isEmpty) return languages.keys.toList();
    return languages.keys.where((name) => name.toLowerCase().contains(q)).toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Language Lens"),
        centerTitle: true,
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            Text(
              "Choose Target Language",
              style: theme.textTheme.titleLarge?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w500,
              ),
            ),

            const SizedBox(height: 20),

            // Search field
            TextField(
              controller: searchController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: "Search language...",
                hintStyle: const TextStyle(color: Colors.white54),
                prefixIcon: Icon(Icons.search, color: theme.colorScheme.secondary),
                filled: true,
                fillColor: theme.colorScheme.surface.withOpacity(0.4),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onChanged: (_) => setState(() {}),
            ),

            const SizedBox(height: 20),

            // List of languages (filtered)
            Expanded(
              child: ListView(
                children: filteredLanguages.map((name) {
                  bool isSelected = selectedValue == name;
                  return Container(
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? theme.colorScheme.primary.withOpacity(0.2)
                          : theme.colorScheme.surface.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ListTile(
                      title: Text(
                        name,
                        style: const TextStyle(color: Colors.white),
                      ),
                      trailing: isSelected
                          ? Icon(Icons.check_circle,
                          color: theme.colorScheme.primary)
                          : null,
                      onTap: () => setState(() => selectedValue = name),
                    ),
                  );
                }).toList(),
              ),
            ),

            const SizedBox(height: 10),

            // Start camera button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: selectedValue == null
                    ? null
                    : () {
                  final code = languages[selectedValue]!;
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => CameraScreen(targetLang: code),
                    ),
                  );
                },
                icon: const Icon(Icons.camera_alt),
                label: const Text("Start Camera"),

                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.colorScheme.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  disabledBackgroundColor:
                  theme.colorScheme.primary.withOpacity(0.2),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

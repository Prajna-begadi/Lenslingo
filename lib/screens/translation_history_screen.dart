import 'package:flutter/material.dart';
import '../../storage/local_storage.dart';

class TranslationHistoryScreen extends StatefulWidget {
  const TranslationHistoryScreen({super.key});

  @override
  State<TranslationHistoryScreen> createState() =>
      _TranslationHistoryScreenState();
}

class _TranslationHistoryScreenState
    extends State<TranslationHistoryScreen> {

  late Future<List<Map<String, dynamic>>> _history;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _load(); // 🔥 reload EVERY time screen is opened
  }

  void _load() {
    _history = LocalStorage.getHistory();
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Translation History"),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline),
            tooltip: "Clear History",
            onPressed: () async {
              await LocalStorage.clearHistory();
              setState(_load);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("History cleared")),
              );
            },
          )
        ],
      ),

      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _history,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final data = snapshot.data ?? [];

          if (data.isEmpty) {
            return const Center(
              child: Text("No translations yet"),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: data.length,
            itemBuilder: (_, i) {
              final item = data[i];
              return Card(
                child: ListTile(
                  title: Text(
                    item["translated"] ?? "",
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    "From: ${item["original"]}",
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: Text(item["lang"] ?? ""),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

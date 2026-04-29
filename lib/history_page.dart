import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final DatabaseReference historyRef = FirebaseDatabase.instance.ref(
      "AtmosScanner/History",
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text("SYSTEM HISTORY"),
        backgroundColor: Colors.blueAccent,
      ),
      body: StreamBuilder(
        stream: historyRef.orderByKey().onValue,
        builder: (context, snapshot) {
          if (snapshot.hasData && snapshot.data!.snapshot.value != null) {
            Map<dynamic, dynamic> data = Map<dynamic, dynamic>.from(
              snapshot.data!.snapshot.value as Map,
            );
            // Sort by key descending (newest first)
            List<dynamic> sortedKeys = data.keys.toList()
              ..sort((a, b) => b.compareTo(a));

            return ListView.builder(
              itemCount: sortedKeys.length,
              itemBuilder: (context, index) {
                var entry = data[sortedKeys[index]];
                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: ListTile(
                    leading: const Icon(
                      Icons.history,
                      color: Colors.blueAccent,
                    ),
                    title: Text(
                      "Gas: ${entry['gas']} PPM | Temp: ${entry['temp']}°C",
                    ),
                    subtitle: Text(
                      "Hum: ${entry['hum']}% | Dist: ${entry['dist']}cm",
                    ),
                    trailing: const Icon(Icons.chevron_right),
                  ),
                );
              },
            );
          }
          return const Center(child: CircularProgressIndicator());
        },
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");

  await Supabase.initialize(
    url: dotenv.env['SUPABASE_URL'] ?? '',
    anonKey: dotenv.env['SUPABASE_ANON_KEY'] ?? '',
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ChaosLog',
      theme: ThemeData.dark().copyWith(
        primaryColor: Colors.blueGrey,
        scaffoldBackgroundColor: const Color(0xFF121212),
        cardColor: const Color(0xFF1E1E1E),
      ),
      home: const ChaosLogScreen(),
    );
  }
}

class ChaosLogScreen extends StatefulWidget {
  const ChaosLogScreen({super.key});

  @override
  State<ChaosLogScreen> createState() => _ChaosLogScreenState();
}

class _ChaosLogScreenState extends State<ChaosLogScreen> {
  final _controller = TextEditingController();
  final _supabase = Supabase.instance.client;
  bool _isProcessing = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ChaosLog')),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<List<Map<String, dynamic>>>(
              stream: _supabase
                  .from('structured_items')
                  .stream(primaryKey: ['id'])
                  .order('created_at', ascending: false),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final items = snapshot.data!;
                if (items.isEmpty) {
                  return const Center(child: Text('No logs yet. Start typing!'));
                }
                return ListView.builder(
                  reverse: true, // Chat style, newest at bottom usually, but here newest at top is fine too. 
                  // Let's stick to standard list for now, or reverse if we want bottom-up.
                  // The prompt says "list of cards at the top", so standard order (top-down) or reverse?
                  // "Chat style: input at bottom, list of cards at top".
                  // Usually chat is bottom-up. I'll use reverse: false and order by desc for now, 
                  // so newest is at top.
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final item = items[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      child: ListTile(
                        title: Text(item['title'] ?? 'Untitled'),
                        subtitle: Text('${item['type']} • ${item['project']}'),
                        leading: const Icon(Icons.article),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          if (_isProcessing) const LinearProgressIndicator(),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: _controller,
              decoration: InputDecoration(
                hintText: 'Type your chaos...',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.send),
                  onPressed: _submitEntry,
                ),
              ),
              onSubmitted: (_) => _submitEntry(),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _submitEntry() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    setState(() => _isProcessing = true);
    _controller.clear();

    try {
      // 1. Optional: Save raw entry first (good practice, but prompt focused on function)
      // await _supabase.from('raw_entries').insert({'content': text});

      // 2. Call Edge Function
      await _supabase.functions.invoke(
        'process-entry',
        body: {'content': text},
      );
      
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      setState(() => _isProcessing = false);
    }
  }
}

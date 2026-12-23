import 'package:flutter/material.dart';

void main() {
  runApp(const BeekeepingApp());
}

class BeekeepingApp extends StatelessWidget {
  const BeekeepingApp({super.key});

  @override
  Widget build(BuildContext context) {
    const seedColor = Color(0xFFD97706);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Beekeeping Management',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: seedColor,
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFFFFBF2),
      ),
      home: const BeekeepingHomePage(),
    );
  }
}

class HiveRecord {
  final String name;
  final String location;
  final String queenStatus;
  final double honeyKg;

  const HiveRecord({
    required this.name,
    required this.location,
    required this.queenStatus,
    required this.honeyKg,
  });
}

class BeekeepingHomePage extends StatefulWidget {
  const BeekeepingHomePage({super.key});

  @override
  State<BeekeepingHomePage> createState() => _BeekeepingHomePageState();
}

class _BeekeepingHomePageState extends State<BeekeepingHomePage> {
  final List<HiveRecord> _hives = [
    const HiveRecord(
      name: 'Hive #01',
      location: 'North Apiaries',
      queenStatus: 'Active',
      honeyKg: 14.5,
    ),
    const HiveRecord(
      name: 'Hive #02',
      location: 'Mustard Field',
      queenStatus: 'New Queen',
      honeyKg: 9.0,
    ),
    const HiveRecord(
      name: 'Hive #03',
      location: 'Orchard Yard',
      queenStatus: 'Needs Check',
      honeyKg: 4.2,
    ),
  ];

  final List<String> _queenOptions = const [
    'Active',
    'New Queen',
    'Needs Check',
    'Queenless',
  ];

  double get _totalHoney =>
      _hives.fold(0.0, (sum, item) => sum + item.honeyKg);

  int get _activeQueens =>
      _hives.where((h) => h.queenStatus == 'Active').length;

  void _openAddHiveDialog() {
    final nameController = TextEditingController();
    final locationController = TextEditingController();
    final honeyController = TextEditingController(text: '0.0');
    String selectedQueen = _queenOptions.first;

    showDialog<void>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('নতুন মৌচাক যোগ করুন'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(
                        labelText: 'হাইভের নাম (যেমন: Hive #04)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: locationController,
                      decoration: const InputDecoration(
                        labelText: 'অবস্থান / খামার',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: selectedQueen,
                      decoration: const InputDecoration(
                        labelText: 'Queen Status',
                        border: OutlineInputBorder(),
                      ),
                      items: _queenOptions
                          .map(
                            (status) => DropdownMenuItem<String>(
                              value: status,
                              child: Text(status),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setDialogState(() => selectedQueen = value);
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: honeyController,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'মধু সংগ্রহ (kg)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('বাতিল'),
                ),
                FilledButton(
                  onPressed: () {
                    final name = nameController.text.trim();
                    final location = locationController.text.trim();
                    final honey = double.tryParse(honeyController.text.trim()) ?? 0.0;

                    if (name.isEmpty) return;

                    setState(() {
                      _hives.add(
                        HiveRecord(
                          name: name,
                          location: location.isEmpty ? 'Main Yard' : location,
                          queenStatus: selectedQueen,
                          honeyKg: honey < 0 ? 0 : honey,
                        ),
                      );
                    });
                    Navigator.pop(context);
                  },
                  child: const Text('সংরক্ষণ'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Color _statusColor(String status, ColorScheme scheme) {
    switch (status) {
      case 'Active':
        return const Color(0xFF16A34A);
      case 'New Queen':
        return scheme.primary;
      case 'Needs Check':
        return const Color(0xFFEA580C);
      default:
        return const Color(0xFFEF4444);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Beekeeping Management'),
        backgroundColor: scheme.primaryContainer.withOpacity(0.55),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddHiveDialog,
        icon: const Icon(Icons.add),
        label: const Text('Add Hive'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              Expanded(
                child: _SummaryCard(
                  title: 'মোট হাইভ',
                  value: '${_hives.length}',
                  icon: Icons.hive,
                  color: scheme.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _SummaryCard(
                  title: 'Active Queen',
                  value: '$_activeQueens',
                  icon: Icons.verified,
                  color: const Color(0xFF16A34A),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _SummaryCard(
            title: 'মোট মধু সংগ্রহ',
            value: '${_totalHoney.toStringAsFixed(1)} kg',
            icon: Icons.water_drop,
            color: const Color(0xFFB45309),
          ),
          const SizedBox(height: 20),
          const Text(
            'হাইভ তালিকা',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          ...List.generate(_hives.length, (index) {
            final hive = _hives[index];
            final badgeColor = _statusColor(hive.queenStatus, scheme);

            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: badgeColor.withOpacity(0.16),
                  foregroundColor: badgeColor,
                  child: const Icon(Icons.hexagon),
                ),
                title: Text(
                  hive.name,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(
                  '${hive.location} • ${hive.queenStatus} • ${hive.honeyKg.toStringAsFixed(1)} kg',
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () {
                    setState(() => _hives.removeAt(index));
                  },
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _SummaryCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(0.30)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontSize: 13)),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

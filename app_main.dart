import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(const BeekeepingManagementApp());
}

class BeekeepingManagementApp extends StatefulWidget {
  const BeekeepingManagementApp({super.key});

  @override
  State<BeekeepingManagementApp> createState() => _BeekeepingManagementAppState();
}

class _BeekeepingManagementAppState extends State<BeekeepingManagementApp> {
  ThemeMode _themeMode = ThemeMode.system;

  void _cycleThemeMode() {
    setState(() {
      _themeMode = switch (_themeMode) {
        ThemeMode.system => ThemeMode.light,
        ThemeMode.light => ThemeMode.dark,
        ThemeMode.dark => ThemeMode.system,
      };
    });
  }

  @override
  Widget build(BuildContext context) {
    final lightScheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFFD97706),
      brightness: Brightness.light,
    );
    final darkScheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFFF59E0B),
      brightness: Brightness.dark,
    );

    return MaterialApp(
      title: 'বি কিপিং ম্যানেজমেন্ট',
      debugShowCheckedModeBanner: false,
      themeMode: _themeMode,
      theme: ThemeData(
        colorScheme: lightScheme,
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFFAF6EE),
        cardTheme: CardThemeData(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: lightScheme.outlineVariant.withValues(alpha: 0.6)),
          ),
        ),
      ),
      darkTheme: ThemeData(
        colorScheme: darkScheme,
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFF12100E),
        cardTheme: CardThemeData(
          elevation: 0,
          color: const Color(0xFF1D1915),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: darkScheme.outlineVariant.withValues(alpha: 0.45)),
          ),
        ),
      ),
      home: HomePage(
        themeMode: _themeMode,
        onCycleTheme: _cycleThemeMode,
      ),
    );
  }
}

class HiveLog {
  final String date;
  final double honeyKg;
  final String note;

  HiveLog({required this.date, required this.honeyKg, required this.note});

  Map<String, dynamic> toJson() => {
        'date': date,
        'honeyKg': honeyKg,
        'note': note,
      };

  factory HiveLog.fromJson(Map<String, dynamic> json) => HiveLog(
        date: json['date'] as String? ?? '',
        honeyKg: (json['honeyKg'] as num?)?.toDouble() ?? 0.0,
        note: json['note'] as String? ?? '',
      );
}

class HiveModel {
  final String id;
  final String name;
  final String location;
  final String queenStatus;
  final List<HiveLog> logs;

  HiveModel({
    required this.id,
    required this.name,
    required this.location,
    required this.queenStatus,
    List<HiveLog>? logs,
  }) : logs = logs ?? [];

  double get totalHoney => logs.fold(0.0, (sum, l) => sum + l.honeyKg);

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'location': location,
        'queenStatus': queenStatus,
        'logs': logs.map((e) => e.toJson()).toList(),
      };

  factory HiveModel.fromJson(Map<String, dynamic> json) => HiveModel(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? '',
        location: json['location'] as String? ?? 'অনির্ধারিত',
        queenStatus: json['queenStatus'] as String? ?? 'সক্রিয় রানি আছে',
        logs: (json['logs'] as List<dynamic>? ?? [])
            .map((e) => HiveLog.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
      );
}

class HomePage extends StatefulWidget {
  final ThemeMode themeMode;
  final VoidCallback onCycleTheme;

  const HomePage({
    super.key,
    required this.themeMode,
    required this.onCycleTheme,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  static const int freeLimit = 5;
  static const MethodChannel _storage =
      MethodChannel('beekeeping_management/storage');

  final List<HiveModel> _hives = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadHives();
  }

  Future<void> _loadHives() async {
    try {
      final raw = await _storage.invokeMethod<String>('load');
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw) as List<dynamic>;
        _hives
          ..clear()
          ..addAll(
            decoded.map(
              (e) => HiveModel.fromJson(Map<String, dynamic>.from(e as Map)),
            ),
          );
      }
    } catch (_) {}
    if (mounted) setState(() => _isLoading = false);
  }

  Future<void> _saveHives() async {
    try {
      final payload = jsonEncode(_hives.map((h) => h.toJson()).toList());
      await _storage.invokeMethod('save', {'data': payload});
    } catch (_) {}
  }

  int get _totalLogs => _hives.fold(0, (sum, h) => sum + h.logs.length);
  double get _totalHoney => _hives.fold(0.0, (sum, h) => sum + h.totalHoney);

  (Color bg, Color fg, IconData icon) _queenBadgeStyle(String status) {
    return switch (status) {
      'নতুন রানি' => (
          const Color(0xFFF59E0B).withValues(alpha: 0.18),
          const Color(0xFFB45309),
          Icons.auto_awesome,
        ),
      'রানিহীন' => (
          const Color(0xFFEF4444).withValues(alpha: 0.18),
          const Color(0xFFB91C1C),
          Icons.warning_amber_rounded,
        ),
      _ => (
          const Color(0xFF16A34A).withValues(alpha: 0.18),
          const Color(0xFF15803D),
          Icons.verified_rounded,
        ),
    };
  }

  IconData get _themeIcon {
    return switch (widget.themeMode) {
      ThemeMode.light => Icons.light_mode_rounded,
      ThemeMode.dark => Icons.dark_mode_rounded,
      ThemeMode.system => Icons.brightness_auto_rounded,
    };
  }

  String get _themeTooltip {
    return switch (widget.themeMode) {
      ThemeMode.light => 'থিম: লাইট (চাপলে ডার্ক)',
      ThemeMode.dark => 'থিম: ডার্ক (চাপলে সিস্টেম)',
      ThemeMode.system => 'থিম: সিস্টেম (চাপলে লাইট)',
    };
  }

  void _showAddHiveDialog() {
    if (_hives.length >= freeLimit) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('ফ্রি ভার্সনে সর্বোচ্চ ৫টি মৌচাক যোগ করা যায়। PRO আনলক করুন!'),
        ),
      );
      return;
    }

    final nameController = TextEditingController();
    final locController = TextEditingController();
    String queenStatus = 'সক্রিয় রানি আছে';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('নতুন মৌচাক যোগ করুন'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'মৌচাকের নাম (যেমন: বক্স #১)'),
              ),
              TextField(
                controller: locController,
                decoration: const InputDecoration(labelText: 'খামারের অবস্থান'),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: queenStatus,
                decoration: const InputDecoration(labelText: 'রানির অবস্থা'),
                items: const [
                  DropdownMenuItem(value: 'সক্রিয় রানি আছে', child: Text('সক্রিয় রানি আছে')),
                  DropdownMenuItem(value: 'নতুন রানি', child: Text('নতুন রানি')),
                  DropdownMenuItem(value: 'রানিহীন', child: Text('রানিহীন')),
                ],
                onChanged: (val) {
                  if (val != null) setDialogState(() => queenStatus = val);
                },
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('বাতিল')),
            FilledButton(
              onPressed: () async {
                final name = nameController.text.trim();
                if (name.isEmpty) return;
                setState(() {
                  _hives.add(
                    HiveModel(
                      id: DateTime.now().millisecondsSinceEpoch.toString(),
                      name: name,
                      location: locController.text.trim().isEmpty
                          ? 'অনির্ধারিত'
                          : locController.text.trim(),
                      queenStatus: queenStatus,
                    ),
                  );
                });
                await _saveHives();
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('সেভ করুন'),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddLogDialog(HiveModel hive) {
    final honeyController = TextEditingController();
    final noteController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('${hive.name} — নতুন লগ'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: honeyController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'সংগৃহীত মধু (কেজি)'),
            ),
            TextField(
              controller: noteController,
              maxLines: 2,
              decoration: const InputDecoration(labelText: 'পরিদর্শনের নোট'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('বাতিল')),
          FilledButton(
            onPressed: () async {
              final honey = double.tryParse(honeyController.text.trim()) ?? 0.0;
              final note = noteController.text.trim();
              if (note.isEmpty && honey == 0.0) return;

              final now = DateTime.now();
              final dateStr = '${now.day}/${now.month}/${now.year}';

              setState(() {
                hive.logs.insert(
                  0,
                  HiveLog(date: dateStr, honeyKg: honey, note: note.isEmpty ? 'মধু সংগ্রহ' : note),
                );
              });
              await _saveHives();
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('লগ যুক্ত করুন'),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(BuildContext context, String label, String value, IconData icon) {
    final scheme = Theme.of(context).colorScheme;
    return Expanded(
      child: Card(
        color: scheme.primaryContainer.withValues(alpha: 0.45),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
          child: Column(
            children: [
              Icon(icon, size: 18, color: scheme.primary),
              const SizedBox(height: 4),
              Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 2),
              Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 11, color: scheme.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQueenBadge(BuildContext context, String status) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final (bg, fg, icon) = _queenBadgeStyle(status);
    final displayFg = isDark
        ? switch (status) {
            'নতুন রানি' => const Color(0xFFFBBF24),
            'রানিহীন' => const Color(0xFFF87171),
            _ => const Color(0xFF4ADE80),
          }
        : fg;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: displayFg),
          const SizedBox(width: 4),
          Text(
            status,
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: displayFg),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('বি কিপিং ম্যানেজমেন্ট'),
        backgroundColor: scheme.primaryContainer,
        foregroundColor: scheme.onPrimaryContainer,
        actions: [
          IconButton(
            onPressed: widget.onCycleTheme,
            icon: Icon(_themeIcon),
            tooltip: _themeTooltip,
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Chip(
              label: Text('Free: ${_hives.length}/$freeLimit'),
              visualDensity: VisualDensity.compact,
            ),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  Row(
                    children: [
                      _buildStatCard(context, 'মোট মৌচাক', '${_hives.length}', Icons.hive),
                      const SizedBox(width: 8),
                      _buildStatCard(
                        context,
                        'মোট মধু (কেজি)',
                        _totalHoney.toStringAsFixed(1),
                        Icons.water_drop_outlined,
                      ),
                      const SizedBox(width: 8),
                      _buildStatCard(
                        context,
                        'মোট পরিদর্শন',
                        '$_totalLogs',
                        Icons.fact_check_outlined,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: _hives.isEmpty
                        ? const Center(
                            child: Text(
                              'এখনো কোনো মৌচাক যোগ করা হয়নি।\nনিচের + বাটনে চাপ দিন।',
                              textAlign: TextAlign.center,
                            ),
                          )
                        : ListView.builder(
                            itemCount: _hives.length,
                            itemBuilder: (ctx, idx) {
                              final hive = _hives[idx];
                              return Card(
                                margin: const EdgeInsets.only(bottom: 10),
                                child: ExpansionTile(
                                  shape: const Border(),
                                  collapsedShape: const Border(),
                                  leading: CircleAvatar(
                                    backgroundColor: scheme.primary,
                                    foregroundColor: scheme.onPrimary,
                                    child: const Icon(Icons.hive),
                                  ),
                                  title: Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          hive.name,
                                          style: const TextStyle(fontWeight: FontWeight.bold),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      _buildQueenBadge(context, hive.queenStatus),
                                    ],
                                  ),
                                  subtitle: Padding(
                                    padding: const EdgeInsets.only(top: 4),
                                    child: Text(
                                      '📍 ${hive.location}  •  🍯 ${hive.totalHoney.toStringAsFixed(1)} কেজি',
                                    ),
                                  ),
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          FilledButton.tonalIcon(
                                            onPressed: () => _showAddLogDialog(hive),
                                            icon: const Icon(Icons.add_comment, size: 18),
                                            label: const Text('লগ যোগ করুন'),
                                          ),
                                          TextButton.icon(
                                            onPressed: () async {
                                              setState(() => _hives.removeAt(idx));
                                              await _saveHives();
                                            },
                                            icon: const Icon(
                                              Icons.delete,
                                              color: Colors.red,
                                              size: 18,
                                            ),
                                            label: const Text(
                                              'মুছুন',
                                              style: TextStyle(color: Colors.red),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    if (hive.logs.isEmpty)
                                      const Padding(
                                        padding: EdgeInsets.all(12),
                                        child: Text('কোনো পরিদর্শন লগ নেই।'),
                                      )
                                    else
                                      ...hive.logs.map(
                                        (log) => ListTile(
                                          dense: true,
                                          leading: const Icon(Icons.note_alt_outlined, size: 18),
                                          title: Text(log.note),
                                          subtitle: Text(log.date),
                                          trailing: log.honeyKg > 0
                                              ? Text(
                                                  '🍯 ${log.honeyKg} কেজি',
                                                  style: const TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                )
                                              : null,
                                        ),
                                      ),
                                  ],
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddHiveDialog,
        icon: const Icon(Icons.add),
        label: const Text('নতুন মৌচাক'),
      ),
    );
  }
}

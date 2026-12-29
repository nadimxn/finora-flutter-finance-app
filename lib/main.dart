import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const Finora());
}

class Finora extends StatefulWidget {
  const Finora({super.key});

  @override
  State<Finora> createState() => _FinoraState();
}

class _FinoraState extends State<Finora> {
  bool dark = false;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Finora',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xff087f75),
        brightness: Brightness.light,
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xff087f75),
        brightness: Brightness.dark,
      ),
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      home: Home(
        toggle: () => setState(() => dark = !dark),
        dark: dark,
      ),
    );
  }
}

class Home extends StatefulWidget {
  final VoidCallback toggle;
  final bool dark;

  const Home({
    super.key,
    required this.toggle,
    required this.dark,
  });

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  List<Map<String, dynamic>> entries = [];
  double budget = 1500;
  int page = 0;
  bool ready = false;

  final categories = [
    'Food',
    'Transport',
    'Shopping',
    'Bills',
    'Salary',
    'Other',
  ];

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    final raw = p.getString('entries');

    if (!mounted) return;

    setState(() {
      entries = raw == null
          ? []
          : List<Map<String, dynamic>>.from(
              (jsonDecode(raw) as List)
                  .map((e) => Map<String, dynamic>.from(e)),
            );

      budget = p.getDouble('budget') ?? 1500;
      ready = true;
    });
  }

  Future<void> save() async {
    final p = await SharedPreferences.getInstance();
    await p.setString('entries', jsonEncode(entries));
    await p.setDouble('budget', budget);
  }

  double total(bool income) {
    return entries.where((e) => e['income'] == income).fold<double>(
          0,
          (a, e) => a + (e['amount'] as num).toDouble(),
        );
  }

  double get spent {
    final month = DateTime.now().toIso8601String().substring(0, 7);

    return entries
        .where(
          (e) =>
              e['income'] == false && (e['date'] as String).startsWith(month),
        )
        .fold<double>(
          0,
          (a, e) => a + (e['amount'] as num).toDouble(),
        );
  }

  String money(num n) => 'RM ${n.toStringAsFixed(2)}';

  Future<void> add() async {
    String description = '';
    String amount = '';
    bool income = false;
    String category = categories.first;

    final form = GlobalKey<FormState>();

    final result = await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, update) => Padding(
          padding: EdgeInsets.fromLTRB(
            24,
            24,
            24,
            MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Form(
            key: form,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'New transaction',
                    style: Theme.of(ctx).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 16),
                  SegmentedButton<bool>(
                    segments: const [
                      ButtonSegment(
                        value: false,
                        label: Text('Expense'),
                      ),
                      ButtonSegment(
                        value: true,
                        label: Text('Income'),
                      ),
                    ],
                    selected: {income},
                    onSelectionChanged: (v) {
                      update(() => income = v.first);
                    },
                  ),
                  TextFormField(
                    onChanged: (v) => description = v,
                    decoration: const InputDecoration(
                      labelText: 'Description',
                    ),
                    validator: (v) => v == null || v.trim().isEmpty
                        ? 'Enter a description'
                        : null,
                  ),
                  TextFormField(
                    onChanged: (v) => amount = v,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Amount (RM)',
                    ),
                    validator: (v) {
                      final n = double.tryParse(v ?? '');

                      if (n == null || !n.isFinite || n <= 0) {
                        return 'Enter a positive amount';
                      }

                      return null;
                    },
                  ),
                  DropdownButtonFormField<String>(
                    initialValue: category,
                    items: categories
                        .map(
                          (c) => DropdownMenuItem(
                            value: c,
                            child: Text(c),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v != null) {
                        update(() => category = v);
                      }
                    },
                    decoration: const InputDecoration(
                      labelText: 'Category',
                    ),
                  ),
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: () {
                      if (form.currentState!.validate()) {
                        Navigator.pop(ctx, {
                          'title': description.trim(),
                          'amount': double.parse(amount),
                          'income': income,
                          'category': category,
                          'date': DateTime.now().toIso8601String(),
                        });
                      }
                    },
                    child: const Text('Save transaction'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    if (result != null && mounted) {
      setState(() => entries.insert(0, result));
      await save();
    }
  }

  Future<void> editBudget() async {
    String input = budget.toStringAsFixed(2);

    final n = await showDialog<double>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Monthly budget'),
        content: TextFormField(
          initialValue: input,
          onChanged: (v) => input = v,
          keyboardType: const TextInputType.numberWithOptions(
            decimal: true,
          ),
          decoration: const InputDecoration(
            prefixText: 'RM ',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final v = double.tryParse(input);

              if (v != null && v.isFinite && v > 0) {
                Navigator.pop(ctx, v);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (n != null && mounted) {
      setState(() => budget = n);
      await save();
    }
  }

  Widget transaction(Map<String, dynamic> e) {
    final income = e['income'] == true;

    return Card(
      child: ListTile(
        leading: CircleAvatar(
          child: Icon(
            income ? Icons.south_west : Icons.north_east,
          ),
        ),
        title: Text(e['title']),
        subtitle: Text(
          '${e['category']} • '
          '${(e['date'] as String).substring(0, 10)}',
        ),
        trailing: Text(
          '${income ? '+' : '−'}${money(e['amount'])}',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: income ? Colors.green : Theme.of(context).colorScheme.error,
          ),
        ),
        onLongPress: () async {
          final ok = await showDialog<bool>(
            context: context,
            builder: (ctx) => AlertDialog(
              title: const Text('Delete transaction?'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: const Text('Cancel'),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(ctx, true),
                  child: const Text('Delete'),
                ),
              ],
            ),
          );

          if (ok == true && mounted) {
            setState(() => entries.remove(e));
            await save();
          }
        },
      ),
    );
  }

  Widget heading(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Text(
        text,
        style: Theme.of(context).textTheme.titleLarge,
      ),
    );
  }

  Widget dashboard() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          'Your money, in focus.',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            gradient: const LinearGradient(
              colors: [
                Color(0xff075e59),
                Color(0xff15988a),
              ],
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'TOTAL BALANCE',
                style: TextStyle(
                  color: Colors.white70,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                money(total(true) - total(false)),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 34,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Income\n${money(total(true))}',
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      'Expenses\n${money(total(false))}',
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        heading('Monthly budget'),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${money(spent)} / ${money(budget)}',
                      ),
                    ),
                    IconButton(
                      onPressed: editBudget,
                      icon: const Icon(Icons.edit_outlined),
                    ),
                  ],
                ),
                LinearProgressIndicator(
                  value: (spent / budget).clamp(0.0, 1.0).toDouble(),
                ),
                const SizedBox(height: 12),
                Text(
                  spent > budget
                      ? 'Over budget by ${money(spent - budget)}'
                      : '${money(budget - spent)} remaining',
                ),
              ],
            ),
          ),
        ),
        heading('Recent activity'),
        if (entries.isEmpty)
          const Text('Add your first transaction to get started.'),
        ...entries.take(5).map(transaction),
        const SizedBox(height: 80),
      ],
    );
  }

  Widget analytics() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        heading('Spending by category'),
        const Text('All recorded expenses'),
        const SizedBox(height: 16),
        for (final c in categories)
          Builder(
            builder: (context) {
              final n = entries
                  .where(
                    (e) => e['income'] == false && e['category'] == c,
                  )
                  .fold<double>(
                    0,
                    (a, e) => a + (e['amount'] as num).toDouble(),
                  );

              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(child: Text(c)),
                          Text(money(n)),
                        ],
                      ),
                      const SizedBox(height: 10),
                      LinearProgressIndicator(
                        value: total(false) == 0 ? 0.0 : n / total(false),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        const SizedBox(height: 80),
      ],
    );
  }

  Widget activity() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        heading('Transactions'),
        if (entries.isEmpty) const Text('No transactions yet.'),
        ...entries.map(transaction),
        const SizedBox(height: 80),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'finora.',
          style: TextStyle(
            fontWeight: FontWeight.w900,
            letterSpacing: -1,
          ),
        ),
        actions: [
          IconButton(
            onPressed: widget.toggle,
            icon: Icon(
              widget.dark
                  ? Icons.light_mode_outlined
                  : Icons.dark_mode_outlined,
            ),
          ),
        ],
      ),
      body: !ready
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : page == 0
              ? dashboard()
              : page == 1
                  ? activity()
                  : analytics(),
      floatingActionButton: ready
          ? FloatingActionButton.extended(
              onPressed: add,
              icon: const Icon(Icons.add),
              label: const Text('Add'),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: page,
        onDestinationSelected: (i) {
          setState(() => page = i);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            label: 'Overview',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            label: 'Activity',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart),
            label: 'Insights',
          ),
        ],
      ),
    );
  }
}

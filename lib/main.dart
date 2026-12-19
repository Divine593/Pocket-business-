import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const PocketBusinessApp());
}

class PocketBusinessApp extends StatelessWidget {
  const PocketBusinessApp({super.key});

  @override
  Widget build(BuildContext context) {
    const navy = Color(0xFF14243A);
    const teal = Color(0xFF13A89E);
    return MaterialApp(
      title: 'Pocket Business OS',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: teal, brightness: Brightness.light),
        scaffoldBackgroundColor: const Color(0xFFF5F7FA),
        appBarTheme: const AppBarTheme(backgroundColor: Color(0xFFF5F7FA), foregroundColor: navy, elevation: 0),
        cardTheme: CardThemeData(color: Colors.white, elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: const BorderSide(color: Color(0xFFE8EDF2)))),
        inputDecorationTheme: InputDecorationTheme(filled: true, fillColor: Colors.white, border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFFE0E6ED))), enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFFE0E6ED)))),
      ),
      home: const BusinessHome(),
    );
  }
}

class BusinessHome extends StatefulWidget {
  const BusinessHome({super.key});

  @override
  State<BusinessHome> createState() => _BusinessHomeState();
}

class _BusinessHomeState extends State<BusinessHome> {
  int _selectedIndex = 0;
  String _businessName = 'My business';
  bool _onboarded = false;
  bool _loadingProfile = true;

  static const _sections = [
    _SectionData('Overview', Icons.space_dashboard_outlined),
    _SectionData('Sales', Icons.point_of_sale_outlined),
    _SectionData('Inventory', Icons.inventory_2_outlined),
    _SectionData('Customers', Icons.people_outline),
    _SectionData('More', Icons.grid_view_rounded),
  ];

  @override
  void initState() {
    super.initState();
    _loadBusinessProfile();
  }

  Future<void> _loadBusinessProfile() async {
    final preferences = await SharedPreferences.getInstance();
    final savedName = preferences.getString('business_name');
    if (!mounted) return;
    setState(() {
      if (savedName != null && savedName.trim().isNotEmpty) {
        _businessName = savedName;
        _onboarded = true;
      }
      _loadingProfile = false;
    });
    if (!_onboarded) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _showOnboarding());
    }
  }

  Future<void> _showOnboarding() async {
    if (!mounted || _onboarded) return;
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Set up your business'),
        content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Give your workspace a name. You can change this later.'),
          const SizedBox(height: 16),
          TextField(controller: controller, autofocus: true, textCapitalization: TextCapitalization.words, decoration: const InputDecoration(labelText: 'Business name', hintText: 'e.g. Divine Stores')),
        ]),
        actions: [
          FilledButton(onPressed: () { final value = controller.text.trim(); if (value.isNotEmpty) Navigator.pop(dialogContext, value); }, child: const Text('Continue')),
        ],
      ),
    );
    controller.dispose();
    if (!mounted) return;
    if (name != null) {
      final preferences = await SharedPreferences.getInstance();
      await preferences.setString('business_name', name);
      if (!mounted) return;
      setState(() { _businessName = name; _onboarded = true; });
    }
    else _showOnboarding();
  }

  @override
  Widget build(BuildContext context) {
    final isOverview = _selectedIndex == 0;
    return Scaffold(
      appBar: AppBar(
        title: Row(children: [Container(width: 38, height: 38, decoration: BoxDecoration(color: const Color(0xFFE1F5F2), borderRadius: BorderRadius.circular(12)), child: const Icon(Icons.account_balance_wallet_outlined, color: Color(0xFF087F78))), const SizedBox(width: 10), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('POCKET BUSINESS', style: TextStyle(fontSize: 10, letterSpacing: 1.3, fontWeight: FontWeight.w800, color: Color(0xFF718096))), Text(_businessName, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700))]))]),
        actions: [IconButton(tooltip: 'Notifications', onPressed: () => _message('Notifications will appear here when enabled.'), icon: const Icon(Icons.notifications_none_rounded)), const SizedBox(width: 6)],
      ),
      body: SafeArea(child: _loadingProfile
          ? const Center(child: CircularProgressIndicator())
          : isOverview ? _dashboard() : _modulePage(_sections[_selectedIndex].label)),
      floatingActionButton: _selectedIndex == 1 ? FloatingActionButton.extended(onPressed: () => _message('Sales entry is coming in Stage 2.'), icon: const Icon(Icons.add), label: const Text('New sale')) : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) => setState(() => _selectedIndex = index),
        destinations: _sections.map((item) => NavigationDestination(icon: Icon(item.icon), label: item.label)).toList(),
      ),
    );
  }

  Widget _dashboard() => ListView(padding: const EdgeInsets.fromLTRB(18, 8, 18, 24), children: [
    const Text('Business overview', style: TextStyle(fontSize: 23, fontWeight: FontWeight.w800, color: Color(0xFF14243A))),
    const SizedBox(height: 5),
    Text('Your numbers will appear here as you record activity.', style: TextStyle(color: Colors.blueGrey.shade600)),
    const SizedBox(height: 18),
    Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF14243A), Color(0xFF203E5D)]), borderRadius: BorderRadius.circular(22)), child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('TOTAL SALES TODAY', style: TextStyle(color: Color(0xFFB8C8D9), fontSize: 11, letterSpacing: 1.1, fontWeight: FontWeight.w700)), SizedBox(height: 9), Text('—', style: TextStyle(color: Colors.white, fontSize: 34, fontWeight: FontWeight.w800)), SizedBox(height: 5), Text('No sales recorded yet', style: TextStyle(color: Color(0xFFD1DCE7), fontSize: 12))]),
    ),
    const SizedBox(height: 14),
    Row(children: [Expanded(child: _metric('Expenses today', '—', Icons.trending_down_rounded)), const SizedBox(width: 12), Expanded(child: _metric('Net profit today', '—', Icons.account_balance_wallet_outlined))]),
    const SizedBox(height: 22),
    const Text('Quick actions', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
    const SizedBox(height: 12),
    GridView.count(crossAxisCount: 2, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), mainAxisSpacing: 10, crossAxisSpacing: 10, childAspectRatio: 2.35, children: [
      _quickAction('Record a sale', Icons.add_shopping_cart, () => setState(() => _selectedIndex = 1)),
      _quickAction('Add product', Icons.add_box_outlined, () => setState(() => _selectedIndex = 2)),
      _quickAction('Add customer', Icons.person_add_alt, () => setState(() => _selectedIndex = 3)),
      _quickAction('View reports', Icons.bar_chart_rounded, () => setState(() => _selectedIndex = 4)),
    ]),
    const SizedBox(height: 20),
    Card(child: Padding(padding: const EdgeInsets.all(17), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [const Icon(Icons.lightbulb_outline_rounded, color: Color(0xFF0A9188)), const SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('Your business workspace is ready', style: TextStyle(fontWeight: FontWeight.w800)), const SizedBox(height: 5), Text('Start by adding products or services, then record your first sale. Your dashboard will update as real records are added.', style: TextStyle(color: Colors.blueGrey.shade700, height: 1.4))]))]))),
  ]);

  Widget _metric(String title, String value, IconData icon) => Card(child: Padding(padding: const EdgeInsets.all(15), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Icon(icon, color: const Color(0xFF0A9188)), const SizedBox(height: 12), Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)), const SizedBox(height: 3), Text(title, style: TextStyle(color: Colors.blueGrey.shade600, fontSize: 12))])));

  Widget _quickAction(String label, IconData icon, VoidCallback action) => InkWell(onTap: action, borderRadius: BorderRadius.circular(15), child: Card(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 12), child: Row(children: [Icon(icon, color: const Color(0xFF0A9188), size: 20), const SizedBox(width: 9), Expanded(child: Text(label, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12)))]))));

  Widget _modulePage(String title) => Center(child: Padding(padding: const EdgeInsets.all(28), child: Column(mainAxisSize: MainAxisSize.min, children: [Icon(_sections[_selectedIndex].icon, size: 48, color: const Color(0xFF0A9188)), const SizedBox(height: 14), Text(title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)), const SizedBox(height: 8), Text('This module is scheduled for the next implementation stage. The navigation is active; full data entry and storage will be added before this module is marked complete.', textAlign: TextAlign.center, style: TextStyle(color: Colors.blueGrey.shade600, height: 1.5)), const SizedBox(height: 18), OutlinedButton.icon(onPressed: () => setState(() => _selectedIndex = 0), icon: const Icon(Icons.home_outlined), label: const Text('Back to overview'))])));

  void _message(String message) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
}

class _SectionData {
  const _SectionData(this.label, this.icon);
  final String label;
  final IconData icon;
}

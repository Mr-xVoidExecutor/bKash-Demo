// The Flutter SDK's Material library remains the available UI dependency.
// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';

void main() => runApp(const WalletApp());

const primary = Color(0xFF5B5FEF);
const dark = Color(0xFF172033);
const page = Color(0xFFF5F6FA);

class WalletApp extends StatelessWidget {
  const WalletApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Wallet',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(useMaterial3: true, scaffoldBackgroundColor: page, colorScheme: ColorScheme.fromSeed(seedColor: primary)),
    home: const WalletHome(),
  );
}

class Tx {
  Tx(this.name, this.ref, this.amount, this.date);
  final String name, ref;
  final double amount;
  final DateTime date;
}

class WalletHome extends StatefulWidget {
  const WalletHome({super.key});
  @override
  State<WalletHome> createState() => _WalletHomeState();
}

class _WalletHomeState extends State<WalletHome> {
  int tab = 0;
  double balance = 12500;
  final List<Tx> records = [
    Tx('Coffee House', 'TXN-2048', -180, DateTime.now().subtract(const Duration(hours: 2))),
    Tx('Monthly allowance', 'TXN-2047', 5000, DateTime.now().subtract(const Duration(days: 1))),
    Tx('Book Store', 'TXN-2046', -650, DateTime.now().subtract(const Duration(days: 2))),
  ];

  void transfer(String name, double amount) {
    setState(() {
      balance -= amount;
      records.insert(0, Tx(name, 'LOCAL-${DateTime.now().millisecondsSinceEpoch}', -amount, DateTime.now()));
      tab = 0;
    });
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Local transfer record created. No money was moved.')));
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      Dashboard(balance: balance, records: records, onSend: () => setState(() => tab = 1)),
      TransferPage(balance: balance, onTransfer: transfer),
      ActivityPage(records: records),
      const ProfilePage(),
    ];
    return Scaffold(
      body: SafeArea(child: IndexedStack(index: tab, children: pages)),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (v) => setState(() => tab = v),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.grid_view_rounded), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.swap_horiz_rounded), label: 'Transfer'),
          NavigationDestination(icon: Icon(Icons.receipt_long_rounded), label: 'Activity'),
          NavigationDestination(icon: Icon(Icons.person_outline_rounded), label: 'Profile'),
        ],
      ),
    );
  }
}

class Dashboard extends StatelessWidget {
  const Dashboard({super.key, required this.balance, required this.records, required this.onSend});
  final double balance;
  final List<Tx> records;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(20), children: [
    Row(children: [
      Container(width: 46, height: 46, decoration: BoxDecoration(color: primary, borderRadius: BorderRadius.circular(15)), child: const Icon(Icons.account_balance_wallet_rounded, color: Colors.white)),
      const SizedBox(width: 12),
      const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Good day,', style: TextStyle(color: Colors.black54, fontSize: 13)),
        Text('Your Wallet', style: TextStyle(color: dark, fontSize: 20, fontWeight: FontWeight.w800)),
      ]),
      const Spacer(),
      IconButton(onPressed: () {}, icon: const Icon(Icons.notifications_none_rounded)),
    ]),
    const SizedBox(height: 24),
    Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF5559E8), Color(0xFF8588FF)]), borderRadius: BorderRadius.circular(25)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('AVAILABLE BALANCE', style: TextStyle(color: Colors.white70, fontSize: 11, letterSpacing: 1.2)),
        const SizedBox(height: 10),
        Text('৳ ${balance.toStringAsFixed(2)}', style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w800)),
        const SizedBox(height: 20),
        const Row(children: [Icon(Icons.shield_outlined, color: Colors.white70, size: 17), SizedBox(width: 7), Text('Local account overview', style: TextStyle(color: Colors.white70, fontSize: 12))]),
      ]),
    ),
    const SizedBox(height: 26),
    const Text('Quick actions', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: dark)),
    const SizedBox(height: 14),
    Row(children: [
      _Action(icon: Icons.send_rounded, label: 'Send', color: primary, onTap: onSend),
      const SizedBox(width: 12),
      _Action(icon: Icons.add_card_rounded, label: 'Add funds', color: const Color(0xFF16A783), onTap: () => _toast(context, 'Local balance is sample data.')),
      const SizedBox(width: 12),
      _Action(icon: Icons.receipt_long_rounded, label: 'History', color: const Color(0xFFFF9B43), onTap: () => _toast(context, 'Open Activity from the navigation bar.')),
    ]),
    const SizedBox(height: 28),
    Row(children: [const Text('Recent activity', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: dark)), const Spacer(), Text('${records.length} records', style: const TextStyle(color: Colors.black45, fontSize: 12))]),
    const SizedBox(height: 10),
    ...records.take(4).map((tx) => TxTile(tx: tx)),
  ]);
}

class _Action extends StatelessWidget {
  const _Action({required this.icon, required this.label, required this.color, required this.onTap});
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Expanded(child: InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(18),
    child: Container(padding: const EdgeInsets.symmetric(vertical: 17), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)), child: Column(children: [
      Container(width: 43, height: 43, decoration: BoxDecoration(color: color.withValues(alpha: .12), borderRadius: BorderRadius.circular(14)), child: Icon(icon, color: color)),
      const SizedBox(height: 9),
      Text(label, style: const TextStyle(fontWeight: FontWeight.w700, color: dark, fontSize: 12)),
    ])),
  ));
}

class TransferPage extends StatefulWidget {
  const TransferPage({super.key, required this.balance, required this.onTransfer});
  final double balance;
  final void Function(String, double) onTransfer;
  @override
  State<TransferPage> createState() => _TransferPageState();
}

class _TransferPageState extends State<TransferPage> {
  final name = TextEditingController();
  final amount = TextEditingController();
  @override
  void dispose() { name.dispose(); amount.dispose(); super.dispose(); }

  void submit() {
    final recipient = name.text.trim();
    final value = double.tryParse(amount.text.trim());
    if (recipient.isEmpty || value == null || value <= 0) {
      _toast(context, 'Enter a recipient name and a valid amount.');
      return;
    }
    if (value > widget.balance) {
      _toast(context, 'Amount exceeds the available balance.');
      return;
    }
    widget.onTransfer(recipient, value);
    name.clear();
    amount.clear();
  }

  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(20), children: [
    const SizedBox(height: 8),
    const Text('Send money', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: dark)),
    const SizedBox(height: 6),
    const Text('Create a local transaction record.', style: TextStyle(color: Colors.black54)),
    const SizedBox(height: 24),
    Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)), child: Row(children: [
      const Icon(Icons.account_balance_wallet_outlined, color: primary),
      const SizedBox(width: 12),
      const Expanded(child: Text('Available balance', style: TextStyle(color: Colors.black54))),
      Text('৳ ${widget.balance.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.w800, color: dark)),
    ])),
    const SizedBox(height: 22),
    _input('Recipient name or local ID', name, Icons.person_outline, textCapitalization: TextCapitalization.words),
    const SizedBox(height: 16),
    _input('Amount (৳)', amount, Icons.payments_outlined, keyboard: const TextInputType.numberWithOptions(decimal: true)),
    const SizedBox(height: 24),
    FilledButton(onPressed: submit, style: FilledButton.styleFrom(backgroundColor: primary, foregroundColor: Colors.white, minimumSize: const Size.fromHeight(54), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))), child: const Text('Confirm transfer')),
    const SizedBox(height: 14),
    const Text('This updates only the on-device sample balance and activity list.', textAlign: TextAlign.center, style: TextStyle(color: Colors.black45, fontSize: 12)),
  ]);
}

Widget _input(String label, TextEditingController controller, IconData icon, {TextInputType? keyboard, TextCapitalization textCapitalization = TextCapitalization.none}) => TextField(
  controller: controller, keyboardType: keyboard, textCapitalization: textCapitalization,
  decoration: InputDecoration(labelText: label, prefixIcon: Icon(icon, color: primary), filled: true, fillColor: Colors.white, border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none)),
);

class ActivityPage extends StatelessWidget {
  const ActivityPage({super.key, required this.records});
  final List<Tx> records;
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(20), children: [
    const SizedBox(height: 8),
    const Text('Activity', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: dark)),
    const SizedBox(height: 6),
    const Text('Recent local transaction records.', style: TextStyle(color: Colors.black54)),
    const SizedBox(height: 20),
    ...records.map((tx) => TxTile(tx: tx)),
  ]);
}

class TxTile extends StatelessWidget {
  const TxTile({super.key, required this.tx});
  final Tx tx;
  @override
  Widget build(BuildContext context) {
    final incoming = tx.amount > 0;
    return Container(margin: const EdgeInsets.only(bottom: 10), padding: const EdgeInsets.all(15), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(17)), child: Row(children: [
      Container(width: 42, height: 42, decoration: BoxDecoration(color: (incoming ? const Color(0xFF16A783) : primary).withValues(alpha: .12), borderRadius: BorderRadius.circular(14)), child: Icon(incoming ? Icons.south_west_rounded : Icons.north_east_rounded, color: incoming ? const Color(0xFF16A783) : primary)),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(tx.name, style: const TextStyle(fontWeight: FontWeight.w700, color: dark)),
        const SizedBox(height: 4),
        Text(tx.ref, style: const TextStyle(color: Colors.black45, fontSize: 11)),
      ])),
      Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
        Text('${incoming ? '+' : '-'}৳ ${tx.amount.abs().toStringAsFixed(2)}', style: TextStyle(fontWeight: FontWeight.w800, color: incoming ? const Color(0xFF16A783) : dark)),
        const SizedBox(height: 4),
        Text('${tx.date.day}/${tx.date.month}/${tx.date.year}', style: const TextStyle(color: Colors.black45, fontSize: 10)),
      ]),
    ]));
  }
}

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(20), children: [
    const SizedBox(height: 12),
    const Center(child: CircleAvatar(radius: 42, backgroundColor: Color(0xFFE7E8FF), child: Icon(Icons.person_rounded, size: 42, color: primary))),
    const SizedBox(height: 14),
    const Center(child: Text('Wallet User', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800, color: dark))),
    const Center(child: Text('Local profile', style: TextStyle(color: Colors.black54))),
    const SizedBox(height: 28),
    _profileItem(Icons.person_outline, 'Account details', 'Sample account information'),
    _profileItem(Icons.lock_outline, 'Security', 'No password or PIN is stored'),
    _profileItem(Icons.settings_outlined, 'Preferences', 'App settings'),
    _profileItem(Icons.info_outline, 'About', 'Wallet application'),
  ]);
}

Widget _profileItem(IconData icon, String title, String subtitle) => Container(margin: const EdgeInsets.only(bottom: 10), padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)), child: Row(children: [
  Icon(icon, color: primary), const SizedBox(width: 13),
  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(title, style: const TextStyle(fontWeight: FontWeight.w700, color: dark)),
    const SizedBox(height: 3), Text(subtitle, style: const TextStyle(color: Colors.black45, fontSize: 12)),
  ])),
  const Icon(Icons.chevron_right_rounded, color: Colors.black38),
]));

void _toast(BuildContext context, String message) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message), behavior: SnackBarBehavior.floating));

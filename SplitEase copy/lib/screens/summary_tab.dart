import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../models/group.dart';
import '../providers/summary_provider.dart';
import '../utils/money.dart';

class SummaryTab extends StatelessWidget {
  final Group group;
  const SummaryTab({super.key, required this.group});

  @override
  Widget build(BuildContext context) {
    // context.watch ensures this widget rebuilds instantly when a transaction is added
    final s = context.watch<SummaryProvider>();
    
    if (s.totalSpent == 0 && s.totalSettled == 0) {
      return const Center(child: Text('No transactions yet. Add an expense!'));
    }

    final catColors = {
      'General': Colors.blue, 'Food': Colors.orange, 'Transport': Colors.purple,
      'Stay': Colors.teal, 'Fun': Colors.pink, 'Other': Colors.grey,
    };
    
    // Filter out categories with 0 spending so fl_chart doesn't crash
    final catEntries = s.perCategory.entries.where((e) => e.value > 0).toList();

    return ListView(padding: const EdgeInsets.all(16), children: [
      // 📊 Totals Card
      Card(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              Text('Total Group Expenses', style: TextStyle(color: Colors.grey[600], fontSize: 14)),
              Text(formatCents(s.totalSpent, currency: group.currency),
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold, color: Colors.teal)),
              const Divider(height: 24),
              Text('Total Cash Settled', style: TextStyle(color: Colors.grey[600], fontSize: 14)),
              Text(formatCents(s.totalSettled, currency: group.currency),
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold, color: Colors.black87)),
            ],
          ),
        ),
      ),
      const SizedBox(height: 24),
      
      // 🥧 Pie Chart
      const Text('Spending by Category', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
      const SizedBox(height: 16),
      SizedBox(
        height: 200,
        child: PieChart(PieChartData(
          sectionsSpace: 2,
          centerSpaceRadius: 40,
          sections: catEntries.map((e) {
            final color = catColors[e.key] ?? Colors.grey;
            return PieChartSectionData(
              value: e.value.toDouble(),
              color: color,
              title: '${(e.value * 100 / s.totalSpent).toStringAsFixed(0)}%',
              titleStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),
              radius: 60,
            );
          }).toList(),
        )),
      ),
      
      const SizedBox(height: 16),
      
      // 🏷️ Legend
      Wrap(spacing: 16, runSpacing: 8, children: catEntries.map((e) => Row(
        mainAxisSize: MainAxisSize.min, 
        children: [
          Container(width: 12, height: 12, decoration: BoxDecoration(
            color: catColors[e.key] ?? Colors.grey,
            shape: BoxShape.circle,
          )),
          const SizedBox(width: 6),
          Text('${e.key}: ${formatCents(e.value, currency: group.currency)}'),
        ],
      )).toList()),
      
      const Divider(height: 48, thickness: 2),
      
      // 👤 Who paid what
      const Text('Who paid how much', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
      const SizedBox(height: 8),
      ...s.perMember.entries.map((e) => ListTile(
        contentPadding: EdgeInsets.zero,
        leading: CircleAvatar(child: Text(group.nameOf(e.key).characters.first.toUpperCase())),
        title: Text(group.nameOf(e.key)),
        trailing: Text(
          formatCents(e.value, currency: group.currency),
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
      )),
    ]);
  }
}

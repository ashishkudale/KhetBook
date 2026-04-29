import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/expense.dart';
import '../providers/app_provider.dart';
import '../utils/constants.dart';

class AnalysisScreen extends StatelessWidget {
  const AnalysisScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Analysis')),
      body: Consumer<AppProvider>(
        builder: (context, provider, _) {
          if (provider.crops.isEmpty) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.bar_chart, size: 72, color: Color(0xFFBDBDBD)),
                  SizedBox(height: 16),
                  Text('No data yet',
                      style: TextStyle(
                          fontSize: 20, fontWeight: FontWeight.w600)),
                  SizedBox(height: 8),
                  Text('Add crops, expenses, and harvest\nto see your analysis',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey)),
                ],
              ),
            );
          }

          final totalRev = provider.totalRevenue();
          final totalExp = provider.totalExpenses();
          final net = provider.netProfit();
          final roi = totalExp > 0 ? net / totalExp * 100 : 0.0;
          final byCat = provider.expensesByCategory();
          final insights = provider.smartInsights();
          final seasonCmp = provider.seasonComparison();

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // ── Summary cards ─────────────────────────────────────────
              Text('Overview',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 2.2,
                children: [
                  _SummaryTile(
                    label: 'Total Crops',
                    value: provider.crops.length.toString(),
                    icon: Icons.grass,
                    color: kGreen800,
                  ),
                  _SummaryTile(
                    label: 'Total Investment',
                    value: fmtCurrency(totalExp),
                    icon: Icons.trending_down,
                    color: kRed700,
                  ),
                  _SummaryTile(
                    label: 'Total Revenue',
                    value: fmtCurrency(totalRev),
                    icon: Icons.trending_up,
                    color: kBlue800,
                  ),
                  _SummaryTile(
                    label: 'Net Profit/Loss',
                    value: '${net >= 0 ? '+' : ''}${fmtCurrency(net)}',
                    icon: net >= 0 ? Icons.thumb_up : Icons.thumb_down,
                    color: net >= 0 ? kGreen800 : kRed700,
                  ),
                ],
              ),
              if (totalExp > 0) ...[
                const SizedBox(height: 8),
                _RoiBadge(roi: roi),
              ],

              // ── Expense breakdown ─────────────────────────────────────
              if (byCat.isNotEmpty) ...[
                const SizedBox(height: 24),
                Text('Expense Breakdown',
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                _ExpensePieChart(byCat: byCat, total: totalExp),
                const SizedBox(height: 12),
                ...(byCat.entries.toList()
                      ..sort((a, b) => b.value.compareTo(a.value)))
                    .map((e) => _CategoryRow(
                          cat: e.key,
                          amount: e.value,
                          total: totalExp,
                        )),
              ],

              // ── Smart insights ─────────────────────────────────────────
              const SizedBox(height: 24),
              Text('Smart Insights',
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              ...insights.map((insight) => _InsightCard(text: insight)),

              // ── Season comparison ──────────────────────────────────────
              if (seasonCmp.isNotEmpty) ...[
                const SizedBox(height: 24),
                Text('Season Comparison',
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                _SeasonTable(data: seasonCmp),
              ],
              const SizedBox(height: 20),
            ],
          );
        },
      ),
    );
  }
}

class _SummaryTile extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  const _SummaryTile(
      {required this.label,
      required this.value,
      required this.icon,
      required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(value,
                    style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: color)),
                Text(label,
                    style: const TextStyle(
                        fontSize: 11, color: Colors.grey),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RoiBadge extends StatelessWidget {
  final double roi;
  const _RoiBadge({required this.roi});

  @override
  Widget build(BuildContext context) {
    final color = roi >= 0 ? kGreen800 : kRed700;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color.withOpacity(0.12), color.withOpacity(0.05)],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(roi >= 0 ? Icons.rocket_launch : Icons.warning_amber,
              color: color, size: 28),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Return on Investment',
                  style: TextStyle(
                      color: color.withOpacity(0.8), fontSize: 12)),
              Text(
                '${roi >= 0 ? '+' : ''}${roi.toStringAsFixed(1)}%',
                style: TextStyle(
                    color: color,
                    fontSize: 22,
                    fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ExpensePieChart extends StatefulWidget {
  final Map<ExpenseCategory, double> byCat;
  final double total;
  const _ExpensePieChart({required this.byCat, required this.total});

  @override
  State<_ExpensePieChart> createState() => _ExpensePieChartState();
}

class _ExpensePieChartState extends State<_ExpensePieChart> {
  int _touchedIndex = -1;

  @override
  Widget build(BuildContext context) {
    final entries = widget.byCat.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return SizedBox(
      height: 200,
      child: PieChart(
        PieChartData(
          pieTouchData: PieTouchData(
            touchCallback: (event, response) {
              setState(() {
                if (!event.isInterestedForInteractions ||
                    response == null ||
                    response.touchedSection == null) {
                  _touchedIndex = -1;
                  return;
                }
                _touchedIndex =
                    response.touchedSection!.touchedSectionIndex;
              });
            },
          ),
          sections: entries.asMap().entries.map((entry) {
            final i = entry.key;
            final cat = entry.value.key;
            final pct = entry.value.value / widget.total * 100;
            final isTouched = i == _touchedIndex;
            return PieChartSectionData(
              color: cat.color,
              value: entry.value.value,
              title: '${pct.toStringAsFixed(0)}%',
              radius: isTouched ? 80 : 65,
              titleStyle: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: Colors.white),
            );
          }).toList(),
          sectionsSpace: 2,
          centerSpaceRadius: 40,
        ),
      ),
    );
  }
}

class _CategoryRow extends StatelessWidget {
  final ExpenseCategory cat;
  final double amount;
  final double total;
  const _CategoryRow(
      {required this.cat, required this.amount, required this.total});

  @override
  Widget build(BuildContext context) {
    final pct = total > 0 ? amount / total : 0.0;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        children: [
          Row(
            children: [
              Icon(cat.icon, color: cat.color, size: 16),
              const SizedBox(width: 8),
              Text(cat.displayName,
                  style: const TextStyle(fontWeight: FontWeight.w500)),
              const Spacer(),
              Text(fmtCurrency(amount),
                  style: const TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(width: 8),
              Text('${(pct * 100).toStringAsFixed(0)}%',
                  style: TextStyle(
                      fontSize: 12, color: cat.color.withOpacity(0.8))),
            ],
          ),
          const SizedBox(height: 4),
          LinearProgressIndicator(
            value: pct,
            color: cat.color,
            backgroundColor: cat.color.withOpacity(0.12),
            borderRadius: BorderRadius.circular(4),
            minHeight: 6,
          ),
        ],
      ),
    );
  }
}

class _InsightCard extends StatelessWidget {
  final String text;
  const _InsightCard({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.amber.shade50,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.amber.shade200),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.lightbulb_outline,
              color: Color(0xFFF57F17), size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(text, style: const TextStyle(fontSize: 13)),
          ),
        ],
      ),
    );
  }
}

class _SeasonTable extends StatelessWidget {
  final Map<String, Map<String, double>> data;
  const _SeasonTable({required this.data});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(12),
      ),
      clipBehavior: Clip.antiAlias,
      child: Table(
        border: TableBorder(
          horizontalInside: BorderSide(color: Colors.grey.shade200),
          verticalInside: BorderSide(color: Colors.grey.shade200),
        ),
        columnWidths: const {
          0: FlexColumnWidth(1.8),
          1: FlexColumnWidth(1.2),
          2: FlexColumnWidth(1.2),
          3: FlexColumnWidth(1.2),
        },
        children: [
          // Header
          TableRow(
            decoration: BoxDecoration(color: kGreen800.withOpacity(0.08)),
            children: const [
              _TCell('Season', isHeader: true),
              _TCell('Revenue', isHeader: true),
              _TCell('Expenses', isHeader: true),
              _TCell('Profit', isHeader: true),
            ],
          ),
          ...data.entries.map((e) {
            final season = e.key;
            final rev = e.value['revenue']!;
            final exp = e.value['expenses']!;
            final profit = e.value['profit']!;
            final seasonColor = kSeasonColors[season] ?? kGreen800;
            return TableRow(
              children: [
                Padding(
                  padding: const EdgeInsets.all(10),
                  child: Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: seasonColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(season,
                            style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600)),
                      ),
                    ],
                  ),
                ),
                _TCell(fmtCurrency(rev), color: kBlue800),
                _TCell(fmtCurrency(exp), color: kRed700),
                _TCell(
                  '${profit >= 0 ? '+' : ''}${fmtCurrency(profit)}',
                  color: profit >= 0 ? kGreen800 : kRed700,
                  bold: true,
                ),
              ],
            );
          }),
        ],
      ),
    );
  }
}

class _TCell extends StatelessWidget {
  final String text;
  final bool isHeader;
  final Color? color;
  final bool bold;
  const _TCell(this.text,
      {this.isHeader = false, this.color, this.bold = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(10),
      child: Text(
        text,
        style: TextStyle(
          fontSize: isHeader ? 11 : 12,
          fontWeight:
              (isHeader || bold) ? FontWeight.bold : FontWeight.normal,
          color: isHeader ? Colors.grey.shade700 : color,
        ),
      ),
    );
  }
}

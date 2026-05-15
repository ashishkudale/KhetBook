import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../utils/app_strings.dart';
import '../models/crop.dart';
import '../models/expense.dart';
import '../providers/app_provider.dart';
import '../utils/constants.dart';

class ExpensesScreen extends StatefulWidget {
  const ExpensesScreen({super.key});

  @override
  State<ExpensesScreen> createState() => _ExpensesScreenState();
}

class _ExpensesScreenState extends State<ExpensesScreen> {
  String? _selectedCropId;
  ExpenseCategory? _selectedCategory;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final s = provider.strings;
    return Scaffold(
      appBar: AppBar(title: Text(s.navExpenses)),
      body: provider.crops.isEmpty
          ? Center(
              child: Text(s.addCropFirstExpense,
                  style: const TextStyle(color: Colors.grey)),
            )
          : _buildBody(context, provider, s),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddSheet(context),
        icon: const Icon(Icons.add),
        label: Text(s.addExpense),
      ),
    );
  }

  Widget _buildBody(
      BuildContext context, AppProvider provider, AppStrings s) {
    final allExpenses = provider.expenses;
    final filtered = allExpenses.where((e) {
      final cropMatch =
          _selectedCropId == null || e.cropId == _selectedCropId;
      final catMatch =
          _selectedCategory == null || e.category == _selectedCategory;
      return cropMatch && catMatch;
    }).toList();

    final byCat =
        provider.expensesByCategory(cropId: _selectedCropId);
    final totalExp = _selectedCropId != null
        ? provider.totalExpensesForCrop(_selectedCropId!)
        : provider.totalExpenses();

    ExpenseCategory? biggestCat;
    if (byCat.isNotEmpty) {
      biggestCat =
          byCat.entries.reduce((a, b) => a.value > b.value ? a : b).key;
    }

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _CropFilterBar(
                crops: provider.crops,
                selectedId: _selectedCropId,
                strings: s,
                onChanged: (id) => setState(() => _selectedCropId = id),
              ),
              if (totalExp > 0)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: Row(
                    children: [
                      _SummaryCard(
                        label: s.totalSpent,
                        value: fmtCurrency(totalExp),
                        color: kRed700,
                      ),
                      const SizedBox(width: 12),
                      if (biggestCat != null)
                        _SummaryCard(
                          label: s.biggestCost,
                          value: s.categoryName(biggestCat),
                          color: biggestCat.color,
                          icon: biggestCat.icon,
                        ),
                    ],
                  ),
                ),
              if (byCat.isNotEmpty)
                _ExpenseBarChart(byCat: byCat, total: totalExp, strings: s),
              const SizedBox(height: 8),
              _CategoryFilterBar(
                selected: _selectedCategory,
                strings: s,
                onChanged: (cat) =>
                    setState(() => _selectedCategory = cat),
              ),
              const Divider(height: 1),
            ],
          ),
        ),
        if (filtered.isEmpty)
          SliverFillRemaining(
            child: Center(
              child: Text(s.noExpensesFound,
                  style: const TextStyle(color: Colors.grey)),
            ),
          )
        else
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, i) => _ExpenseItem(
                expense: filtered[i],
                cropName: provider.crops
                    .where((c) => c.id == filtered[i].cropId)
                    .map((c) => c.name)
                    .firstOrNull,
                strings: s,
                onDelete: () => provider.deleteExpense(filtered[i].id),
                onEdit: () => _showEditSheet(context, filtered[i]),
              ),
              childCount: filtered.length,
            ),
          ),
      ],
    );
  }

  void _showAddSheet(BuildContext context) {
    final provider = context.read<AppProvider>();
    if (provider.crops.isEmpty) return;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _AddExpenseSheet(
          initialCropId: _selectedCropId ?? provider.crops.first.id),
    );
  }

  void _showEditSheet(BuildContext context, Expense expense) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _AddExpenseSheet(
          initialCropId: expense.cropId, existing: expense),
    );
  }
}

class _CropFilterBar extends StatelessWidget {
  final List<Crop> crops;
  final String? selectedId;
  final ValueChanged<String?> onChanged;
  final AppStrings strings;
  const _CropFilterBar(
      {required this.crops,
      required this.selectedId,
      required this.onChanged,
      required this.strings});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        children: [
          _FilterChip(
              label: strings.allCrops,
              selected: selectedId == null,
              onTap: () => onChanged(null)),
          ...crops.map((c) => _FilterChip(
                label: c.name,
                selected: selectedId == c.id,
                onTap: () => onChanged(c.id),
              )),
        ],
      ),
    );
  }
}

class _CategoryFilterBar extends StatelessWidget {
  final ExpenseCategory? selected;
  final ValueChanged<ExpenseCategory?> onChanged;
  final AppStrings strings;
  const _CategoryFilterBar(
      {required this.selected,
      required this.onChanged,
      required this.strings});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        children: [
          _FilterChip(
              label: strings.all,
              selected: selected == null,
              onTap: () => onChanged(null)),
          ...ExpenseCategory.values.map((cat) => _FilterChip(
                label: strings.categoryName(cat),
                selected: selected == cat,
                color: cat.color,
                onTap: () => onChanged(selected == cat ? null : cat),
              )),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color? color;
  const _FilterChip(
      {required this.label,
      required this.selected,
      required this.onTap,
      this.color});

  @override
  Widget build(BuildContext context) {
    final c = color ?? kGreen800;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        decoration: BoxDecoration(
          color: selected ? c.withOpacity(0.15) : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
              color: selected ? c : Colors.grey.shade300, width: 1.2),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? c : Colors.grey.shade700,
            fontSize: 13,
            fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final IconData? icon;
  const _SummaryCard(
      {required this.label,
      required this.value,
      required this.color,
      this.icon});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.25)),
        ),
        child: Row(
          children: [
            if (icon != null) ...[
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 8),
            ],
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style:
                        TextStyle(fontSize: 11, color: color.withOpacity(0.8))),
                Text(value,
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: color)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ExpenseBarChart extends StatelessWidget {
  final Map<ExpenseCategory, double> byCat;
  final double total;
  final AppStrings strings;
  const _ExpenseBarChart(
      {required this.byCat, required this.total, required this.strings});

  @override
  Widget build(BuildContext context) {
    final entries =
        byCat.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    final maxVal = entries.first.value * 1.2;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(strings.expenseBreakdown,
              style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 12),
          SizedBox(
            height: 180,
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: maxVal,
                barTouchData: BarTouchData(
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipItem: (group, groupIndex, rod, rodIndex) {
                      final cat = entries[groupIndex].key;
                      return BarTooltipItem(
                        '${strings.categoryName(cat)}\n${fmtCurrency(rod.toY)}',
                        const TextStyle(color: Colors.white, fontSize: 12),
                      );
                    },
                  ),
                ),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 44,
                      getTitlesWidget: (v, _) => Text(
                        fmtCurrency(v),
                        style: const TextStyle(fontSize: 9),
                      ),
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (v, _) {
                        final idx = v.toInt();
                        if (idx < 0 || idx >= entries.length) {
                          return const SizedBox();
                        }
                        return Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            strings.categoryName(entries[idx].key),
                            style: const TextStyle(fontSize: 8),
                            textAlign: TextAlign.center,
                          ),
                        );
                      },
                    ),
                  ),
                ),
                gridData: const FlGridData(show: true),
                borderData: FlBorderData(show: false),
                barGroups: entries.asMap().entries.map((e) {
                  return BarChartGroupData(
                    x: e.key,
                    barRods: [
                      BarChartRodData(
                        toY: e.value.value,
                        color: e.value.key.color,
                        width: 16,
                        borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(4)),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ExpenseItem extends StatelessWidget {
  final Expense expense;
  final String? cropName;
  final VoidCallback onDelete;
  final VoidCallback onEdit;
  final AppStrings strings;
  const _ExpenseItem(
      {required this.expense,
      this.cropName,
      required this.onDelete,
      required this.onEdit,
      required this.strings});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: expense.category.color.withOpacity(0.15),
        child: Icon(expense.category.icon,
            color: expense.category.color, size: 20),
      ),
      title: Text(strings.categoryName(expense.category),
          style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (cropName != null)
            Text(cropName!, style: const TextStyle(fontSize: 12)),
          if (expense.description != null && expense.description!.isNotEmpty)
            Text(expense.description!,
                style: const TextStyle(fontSize: 12, color: Colors.grey)),
          Text(fmtDate(expense.date),
              style: const TextStyle(fontSize: 11, color: Colors.grey)),
        ],
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(fmtCurrency(expense.amount),
              style: const TextStyle(
                  fontWeight: FontWeight.bold, color: kRed700, fontSize: 15)),
          IconButton(
            onPressed: onEdit,
            icon: const Icon(Icons.edit_outlined, size: 18),
            color: Colors.blueGrey,
          ),
          IconButton(
            onPressed: onDelete,
            icon: const Icon(Icons.delete_outline, size: 18),
            color: Colors.red,
          ),
        ],
      ),
    );
  }
}

// ─── Add Expense Sheet ─────────────────────────────────────────────────────

class _AddExpenseSheet extends StatefulWidget {
  final String initialCropId;
  final Expense? existing;
  const _AddExpenseSheet({required this.initialCropId, this.existing});

  @override
  State<_AddExpenseSheet> createState() => _AddExpenseSheetState();
}

class _AddExpenseSheetState extends State<_AddExpenseSheet> {
  final _formKey = GlobalKey<FormState>();
  late String _cropId;
  late ExpenseCategory _category;
  final _amountCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  late DateTime _date;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _cropId = e?.cropId ?? widget.initialCropId;
    _category = e?.category ?? ExpenseCategory.seeds;
    _amountCtrl.text = e != null ? e.amount.toString() : '';
    _descCtrl.text = e?.description ?? '';
    _date = e?.date ?? DateTime.now();
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.read<AppProvider>();
    final s = provider.strings;
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(_isEditing ? s.editExpense : s.addExpense,
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold)),
                const Spacer(),
                IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close)),
              ],
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              value: _cropId,
              decoration: InputDecoration(
                labelText: s.crop,
                border: const OutlineInputBorder(),
                prefixIcon: const Icon(Icons.grass),
              ),
              items: provider.crops
                  .map((c) =>
                      DropdownMenuItem(value: c.id, child: Text(c.name)))
                  .toList(),
              onChanged: (v) => setState(() => _cropId = v!),
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<ExpenseCategory>(
              value: _category,
              decoration: InputDecoration(
                labelText: s.category,
                border: const OutlineInputBorder(),
                prefixIcon: const Icon(Icons.category),
              ),
              items: ExpenseCategory.values
                  .map((cat) => DropdownMenuItem(
                        value: cat,
                        child: Row(
                          children: [
                            Icon(cat.icon, color: cat.color, size: 18),
                            const SizedBox(width: 8),
                            Text(s.categoryName(cat)),
                          ],
                        ),
                      ))
                  .toList(),
              onChanged: (v) => setState(() => _category = v!),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _amountCtrl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: s.amountRs,
                border: const OutlineInputBorder(),
                prefixIcon: const Icon(Icons.currency_rupee),
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return s.validRequired;
                if (double.tryParse(v) == null) return s.validNumber;
                if (double.parse(v) <= 0) return s.validPositive;
                return null;
              },
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _descCtrl,
              decoration: InputDecoration(
                labelText: s.descriptionOptional,
                border: const OutlineInputBorder(),
                prefixIcon: const Icon(Icons.notes),
              ),
            ),
            const SizedBox(height: 14),
            InkWell(
              onTap: _pickDate,
              borderRadius: BorderRadius.circular(8),
              child: InputDecorator(
                decoration: InputDecoration(
                  labelText: s.date,
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.calendar_today),
                ),
                child: Text(fmtDate(_date)),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _submit,
                child: Text(_isEditing ? s.saveChanges : s.addExpense,
                    style: const TextStyle(fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2015),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (d != null) setState(() => _date = d);
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final provider = context.read<AppProvider>();
    final amount = double.parse(_amountCtrl.text);
    final desc = _descCtrl.text.trim().isEmpty ? null : _descCtrl.text.trim();
    if (_isEditing) {
      provider.updateExpense(
        id: widget.existing!.id,
        cropId: _cropId,
        category: _category,
        amount: amount,
        description: desc,
        date: _date,
      );
    } else {
      provider.addExpense(
        cropId: _cropId,
        category: _category,
        amount: amount,
        description: desc,
        date: _date,
      );
    }
    Navigator.pop(context);
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../utils/app_strings.dart';
import '../models/crop.dart';
import '../providers/app_provider.dart';
import '../utils/constants.dart';

class CropsScreen extends StatelessWidget {
  const CropsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final s = provider.strings;
    return Scaffold(
      appBar: AppBar(
        title: const Text('KhetBook'),
        actions: [
          TextButton(
            onPressed: provider.toggleLocale,
            child: Text(
              s.langToggle,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Image.asset('assets/leaf.png',
                width: 28, errorBuilder: (_, __, ___) => const SizedBox()),
          ),
        ],
      ),
      body: provider.crops.isEmpty
          ? _EmptyState(strings: s, onAdd: () => _showAddDialog(context))
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: provider.crops.length,
              itemBuilder: (context, i) =>
                  _CropCard(crop: provider.crops[i], provider: provider),
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddDialog(context),
        icon: const Icon(Icons.add),
        label: Text(s.addCrop),
      ),
    );
  }

  void _showAddDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => const _AddCropSheet(),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final VoidCallback onAdd;
  final AppStrings strings;
  const _EmptyState({required this.onAdd, required this.strings});

  @override
  Widget build(BuildContext context) {
    final s = strings;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.grass, size: 72, color: Color(0xFFBDBDBD)),
          const SizedBox(height: 16),
          Text(s.noCropsYet,
              style:
                  const TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Text(s.noCropsSub,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey)),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: onAdd,
            icon: const Icon(Icons.add),
            label: Text(s.addCrop),
          ),
        ],
      ),
    );
  }
}

String _fmtKg(double kg) {
  if (kg >= 1000) return '${(kg / 1000).toStringAsFixed(1)} T';
  if (kg >= 100) return '${(kg / 100).toStringAsFixed(1)} Q';
  return '${kg.toStringAsFixed(0)} kg';
}

class _CropCard extends StatelessWidget {
  final Crop crop;
  final AppProvider provider;
  const _CropCard({required this.crop, required this.provider});

  @override
  Widget build(BuildContext context) {
    final s = provider.strings;
    final profit = provider.profitForCrop(crop.id);
    final totalExp = provider.totalExpensesForCrop(crop.id);
    final harvestCount = provider.harvestsForCrop(crop.id).length;
    final stockKg = provider.stockForCropInKg(crop.id);
    final seasonColor = kSeasonColors[crop.season] ?? kGreen800;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        crop.name,
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      if (crop.marathiName != null)
                        Text(crop.marathiName!,
                            style: const TextStyle(
                                fontSize: 13, color: Colors.grey)),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: seasonColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: seasonColor.withOpacity(0.4)),
                  ),
                  child: Text(
                    s.seasonName(crop.season),
                    style: TextStyle(
                        color: seasonColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 16,
              runSpacing: 6,
              children: [
                _InfoChip(
                    icon: Icons.straighten,
                    label: '${crop.landArea} acres'),
                _InfoChip(
                    icon: Icons.calendar_today,
                    label: '${s.sown}: ${fmtDate(crop.sowingDate)}'),
                if (totalExp > 0)
                  _InfoChip(
                      icon: Icons.trending_down,
                      label: '${s.cost}: ${fmtCurrency(totalExp)}',
                      color: kRed700),
                if (harvestCount > 0)
                  _InfoChip(
                      icon: Icons.agriculture,
                      label: s.harvestCount(harvestCount),
                      color: kGreen800),
                if (stockKg > 0)
                  _InfoChip(
                      icon: Icons.inventory_2_outlined,
                      label: '${s.stock}: ${_fmtKg(stockKg)}',
                      color: kAmber700),
              ],
            ),
            if (profit != null) ...[
              const SizedBox(height: 10),
              _ProfitBadge(profit: profit, landArea: crop.landArea, strings: s),
            ],
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: () => _confirmDelete(context, s),
                icon: const Icon(Icons.delete_outline, size: 18),
                label: Text(s.delete),
                style: TextButton.styleFrom(foregroundColor: Colors.red),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context, AppStrings s) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.deleteCropTitle),
        content: Text(s.deleteCropConfirm(crop.name)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(s.cancel)),
          FilledButton(
            onPressed: () {
              provider.deleteCrop(crop.id);
              Navigator.pop(ctx);
            },
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: Text(s.delete),
          ),
        ],
      ),
    );
  }
}

class _ProfitBadge extends StatelessWidget {
  final double profit;
  final double landArea;
  final AppStrings strings;
  const _ProfitBadge(
      {required this.profit,
      required this.landArea,
      required this.strings});

  @override
  Widget build(BuildContext context) {
    final isProfit = profit >= 0;
    final color = isProfit ? kGreen800 : kRed700;
    final perAcre = landArea > 0 ? profit / landArea : profit;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(isProfit ? Icons.trending_up : Icons.trending_down,
              color: color, size: 18),
          const SizedBox(width: 6),
          Text(
            '${isProfit ? '+' : ''}${fmtCurrency(profit)} ${strings.net}  |  ${fmtCurrency(perAcre)}${strings.perAcre}',
            style: TextStyle(
                color: color, fontWeight: FontWeight.w700, fontSize: 13),
          ),
        ],
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color? color;
  const _InfoChip({required this.icon, required this.label, this.color});

  @override
  Widget build(BuildContext context) {
    final c = color ?? Colors.grey.shade700;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: c),
        const SizedBox(width: 4),
        Text(label, style: TextStyle(fontSize: 13, color: c)),
      ],
    );
  }
}

// ─── Add Crop Bottom Sheet ─────────────────────────────────────────────────

class _AddCropSheet extends StatefulWidget {
  const _AddCropSheet();

  @override
  State<_AddCropSheet> createState() => _AddCropSheetState();
}

class _AddCropSheetState extends State<_AddCropSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  String? _marathiName;
  String _season = kSeasons.first;
  final _areaController = TextEditingController();
  DateTime _sowingDate = DateTime.now();

  @override
  void dispose() {
    _nameController.dispose();
    _areaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.read<AppProvider>().strings;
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
                Text(s.addCropSeason,
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold)),
                const Spacer(),
                IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close)),
              ],
            ),
            const SizedBox(height: 16),
            Autocomplete<Map<String, String>>(
              optionsBuilder: (textEditingValue) {
                if (textEditingValue.text.isEmpty) return const [];
                final query = textEditingValue.text.toLowerCase();
                return kCropSuggestions.where((c) {
                  return c['name']!.toLowerCase().contains(query) ||
                      c['marathi']!.contains(query);
                }).cast<Map<String, String>>();
              },
              displayStringForOption: (opt) =>
                  s.isMarathi ? opt['marathi']! : opt['name']!,
              onSelected: (opt) {
                _nameController.text = opt['name']!;
                setState(() {
                  _marathiName = opt['marathi'];
                  _season = opt['season'] ?? kSeasons.first;
                });
              },
              fieldViewBuilder:
                  (context, controller, focusNode, onFieldSubmitted) {
                _nameController.text = controller.text;
                return TextFormField(
                  controller: controller,
                  focusNode: focusNode,
                  decoration: InputDecoration(
                    labelText: s.cropName,
                    hintText: s.cropNameHint,
                    border: const OutlineInputBorder(),
                    prefixIcon: const Icon(Icons.grass),
                  ),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? s.validRequired : null,
                );
              },
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              value: _season,
              decoration: InputDecoration(
                labelText: s.season,
                border: const OutlineInputBorder(),
                prefixIcon: const Icon(Icons.wb_sunny_outlined),
              ),
              items: kSeasons
                  .map((season) => DropdownMenuItem(
                      value: season, child: Text(s.seasonName(season))))
                  .toList(),
              onChanged: (v) => setState(() => _season = v!),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _areaController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: s.landArea,
                border: const OutlineInputBorder(),
                prefixIcon: const Icon(Icons.straighten),
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return s.validRequired;
                if (double.tryParse(v) == null) return s.validNumber;
                if (double.parse(v) <= 0) return s.validPositive;
                return null;
              },
            ),
            const SizedBox(height: 14),
            InkWell(
              onTap: _pickDate,
              borderRadius: BorderRadius.circular(8),
              child: InputDecorator(
                decoration: InputDecoration(
                  labelText: s.sowingDate,
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.calendar_today),
                ),
                child: Text(fmtDate(_sowingDate)),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _submit,
                child: Text(s.addCrop,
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
      initialDate: _sowingDate,
      firstDate: DateTime(2015),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (d != null) setState(() => _sowingDate = d);
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final provider = context.read<AppProvider>();
    provider.addCrop(
      name: _nameController.text.trim(),
      marathiName: _marathiName,
      season: _season,
      landArea: double.parse(_areaController.text),
      sowingDate: _sowingDate,
    );
    Navigator.pop(context);
  }
}

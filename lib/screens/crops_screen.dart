import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/crop.dart';
import '../models/harvest.dart';
import '../providers/app_provider.dart';
import '../utils/constants.dart';

class CropsScreen extends StatelessWidget {
  const CropsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('KhetBook'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Image.asset('assets/leaf.png',
                width: 28, errorBuilder: (_, __, ___) => const SizedBox()),
          ),
        ],
      ),
      body: Consumer<AppProvider>(
        builder: (context, provider, _) {
          if (provider.crops.isEmpty) {
            return _EmptyState(onAdd: () => _showAddDialog(context));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: provider.crops.length,
            itemBuilder: (context, i) =>
                _CropCard(crop: provider.crops[i], provider: provider),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddDialog(context),
        icon: const Icon(Icons.add),
        label: const Text('Add Crop'),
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
  const _EmptyState({required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.grass, size: 72, color: Color(0xFFBDBDBD)),
          const SizedBox(height: 16),
          const Text('No crops yet',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          const Text('Tap the button below to add your first crop season',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey)),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: onAdd,
            icon: const Icon(Icons.add),
            label: const Text('Add Crop'),
          ),
        ],
      ),
    );
  }
}

class _CropCard extends StatelessWidget {
  final Crop crop;
  final AppProvider provider;
  const _CropCard({required this.crop, required this.provider});

  @override
  Widget build(BuildContext context) {
    final profit = provider.profitForCrop(crop.id);
    final totalExp = provider.totalExpensesForCrop(crop.id);
    final harvest = provider.harvestForCrop(crop.id);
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
                    crop.season,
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
                    label: 'Sown: ${fmtDate(crop.sowingDate)}'),
                if (totalExp > 0)
                  _InfoChip(
                      icon: Icons.trending_down,
                      label: 'Cost: ${fmtCurrency(totalExp)}',
                      color: kRed700),
                if (harvest != null)
                  _InfoChip(
                      icon: Icons.agriculture,
                      label:
                          '${harvest.yieldQty} ${harvest.yieldUnit.displayName}',
                      color: kGreen800),
              ],
            ),
            if (profit != null) ...[
              const SizedBox(height: 10),
              _ProfitBadge(profit: profit, landArea: crop.landArea),
            ],
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: () => _confirmDelete(context),
                icon: const Icon(Icons.delete_outline, size: 18),
                label: const Text('Delete'),
                style: TextButton.styleFrom(foregroundColor: Colors.red),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Crop?'),
        content: Text(
            'This will delete "${crop.name}" and all its expenses & harvest data.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              provider.deleteCrop(crop.id);
              Navigator.pop(ctx);
            },
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}

class _ProfitBadge extends StatelessWidget {
  final double profit;
  final double landArea;
  const _ProfitBadge({required this.profit, required this.landArea});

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
            '${isProfit ? '+' : ''}${fmtCurrency(profit)} net  |  ${fmtCurrency(perAcre)}/acre',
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
                const Text('Add Crop Season',
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const Spacer(),
                IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close)),
              ],
            ),
            const SizedBox(height: 16),
            // Crop name with autocomplete
            Autocomplete<Map<String, String>>(
              optionsBuilder: (textEditingValue) {
                if (textEditingValue.text.isEmpty) {
                  return const [];
                }
                final query = textEditingValue.text.toLowerCase();
                return kCropSuggestions.where((c) {
                  return c['name']!.toLowerCase().contains(query) ||
                      c['marathi']!.contains(query);
                }).cast<Map<String, String>>();
              },
              displayStringForOption: (opt) => opt['name']!,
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
                  decoration: const InputDecoration(
                    labelText: 'Crop Name',
                    hintText: 'e.g. Wheat, गहू',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.grass),
                  ),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Required' : null,
                );
              },
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              value: _season,
              decoration: const InputDecoration(
                labelText: 'Season',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.wb_sunny_outlined),
              ),
              items: kSeasons
                  .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                  .toList(),
              onChanged: (v) => setState(() => _season = v!),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _areaController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Land Area (acres)',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.straighten),
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Required';
                if (double.tryParse(v) == null) return 'Enter a valid number';
                if (double.parse(v) <= 0) return 'Must be > 0';
                return null;
              },
            ),
            const SizedBox(height: 14),
            InkWell(
              onTap: _pickDate,
              borderRadius: BorderRadius.circular(8),
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Sowing Date',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.calendar_today),
                ),
                child: Text(fmtDate(_sowingDate)),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _submit,
                child: const Text('Add Crop', style: TextStyle(fontSize: 16)),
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

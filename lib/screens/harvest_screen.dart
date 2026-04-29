import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/crop.dart';
import '../models/harvest.dart';
import '../providers/app_provider.dart';
import '../utils/constants.dart';

class HarvestScreen extends StatelessWidget {
  const HarvestScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Harvest & Sale')),
      body: Consumer<AppProvider>(
        builder: (context, provider, _) {
          if (provider.crops.isEmpty) {
            return const Center(
              child: Text('Add a crop first to record harvest',
                  style: TextStyle(color: Colors.grey)),
            );
          }

          if (provider.harvests.isEmpty) {
            return _EmptyHarvest(onAdd: () => _showAddSheet(context, provider));
          }

          return ListView(
            padding: const EdgeInsets.all(12),
            children: [
              ...provider.crops
                  .where((c) =>
                      provider.harvestForCrop(c.id) != null)
                  .map((crop) => _HarvestCard(
                        crop: crop,
                        harvest: provider.harvestForCrop(crop.id)!,
                        provider: provider,
                      )),
              const SizedBox(height: 80),
            ],
          );
        },
      ),
      floatingActionButton: Consumer<AppProvider>(
        builder: (context, provider, _) => FloatingActionButton.extended(
          onPressed: () => _showAddSheet(context, provider),
          icon: const Icon(Icons.add),
          label: const Text('Record Harvest'),
        ),
      ),
    );
  }

  void _showAddSheet(BuildContext context, AppProvider provider) {
    final cropsWithoutHarvest =
        provider.crops.where((c) => provider.harvestForCrop(c.id) == null).toList();
    if (cropsWithoutHarvest.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('All crops already have harvest records.')),
      );
      return;
    }
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) =>
          _AddHarvestSheet(availableCrops: cropsWithoutHarvest),
    );
  }
}

class _EmptyHarvest extends StatelessWidget {
  final VoidCallback onAdd;
  const _EmptyHarvest({required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.agriculture, size: 72, color: Color(0xFFBDBDBD)),
          const SizedBox(height: 16),
          const Text('No harvests yet',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          const Text('Record your yield and sale details here',
              style: TextStyle(color: Colors.grey)),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: onAdd,
            icon: const Icon(Icons.add),
            label: const Text('Record Harvest'),
          ),
        ],
      ),
    );
  }
}

class _HarvestCard extends StatelessWidget {
  final Crop crop;
  final HarvestSale harvest;
  final AppProvider provider;
  const _HarvestCard(
      {required this.crop, required this.harvest, required this.provider});

  @override
  Widget build(BuildContext context) {
    final totalExp = provider.totalExpensesForCrop(crop.id);
    final profit = harvest.totalRevenue - totalExp;
    final yieldPerAcre =
        crop.landArea > 0 ? harvest.yieldQty / crop.landArea : harvest.yieldQty;
    final isMspBelow =
        harvest.msp != null && harvest.salePrice < harvest.msp!;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Expanded(
                  child: Text(crop.name,
                      style: const TextStyle(
                          fontSize: 17, fontWeight: FontWeight.bold)),
                ),
                _GradeBadge(grade: harvest.qualityGrade),
                const SizedBox(width: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: (kSeasonColors[crop.season] ?? kGreen800)
                        .withOpacity(0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(crop.season,
                      style: TextStyle(
                          fontSize: 11,
                          color:
                              kSeasonColors[crop.season] ?? kGreen800)),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Yield & Revenue row
            Row(
              children: [
                _StatBox(
                  label: 'Yield',
                  value:
                      '${harvest.yieldQty} ${harvest.yieldUnit.displayName}',
                  color: kGreen800,
                  icon: Icons.scale,
                ),
                const SizedBox(width: 10),
                _StatBox(
                  label: 'Revenue',
                  value: fmtCurrency(harvest.totalRevenue),
                  color: kBlue800,
                  icon: Icons.currency_rupee,
                ),
                const SizedBox(width: 10),
                _StatBox(
                  label: 'Yield/Acre',
                  value:
                      '${yieldPerAcre.toStringAsFixed(1)} ${harvest.yieldUnit.displayName}',
                  color: kAmber700,
                  icon: Icons.straighten,
                ),
              ],
            ),
            const SizedBox(height: 10),
            // Price details
            Wrap(
              spacing: 16,
              runSpacing: 4,
              children: [
                _DetailRow(
                    label: 'Sale Price',
                    value:
                        '₹${harvest.salePrice}/${harvest.yieldUnit.displayName}'),
                if (harvest.msp != null)
                  _DetailRow(
                      label: 'MSP',
                      value:
                          '₹${harvest.msp}/${harvest.yieldUnit.displayName}',
                      valueColor: isMspBelow ? kRed700 : kGreen800),
                if (harvest.buyerName != null)
                  _DetailRow(label: 'Buyer', value: harvest.buyerName!),
                _DetailRow(
                    label: 'Harvested',
                    value: fmtDate(harvest.harvestDate)),
              ],
            ),
            if (isMspBelow) ...[
              const SizedBox(height: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: kRed700.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: kRed700.withOpacity(0.3)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.warning_amber,
                        color: kRed700, size: 16),
                    const SizedBox(width: 6),
                    Text(
                      'Sold below MSP by ₹${(harvest.msp! - harvest.salePrice).toStringAsFixed(0)}/${harvest.yieldUnit.displayName}',
                      style: const TextStyle(
                          color: kRed700, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 10),
            // Profit line
            if (totalExp > 0) ...[
              const Divider(height: 1),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Text('Net Profit/Loss:',
                      style: TextStyle(fontWeight: FontWeight.w600)),
                  const Spacer(),
                  Text(
                    '${profit >= 0 ? '+' : ''}${fmtCurrency(profit)}',
                    style: TextStyle(
                      color: profit >= 0 ? kGreen800 : kRed700,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ],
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
        title: const Text('Delete Harvest?'),
        content:
            Text('Remove harvest record for "${crop.name}"?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              provider.deleteHarvest(harvest.id);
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

class _GradeBadge extends StatelessWidget {
  final String grade;
  const _GradeBadge({required this.grade});

  Color get _color {
    switch (grade) {
      case 'A+':
        return const Color(0xFF1B5E20);
      case 'A':
        return kGreen800;
      case 'B':
        return kAmber700;
      case 'C':
        return kRed700;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: _color,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        'Grade $grade',
        style:
            const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final IconData icon;
  const _StatBox(
      {required this.label,
      required this.value,
      required this.color,
      required this.icon});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: color.withOpacity(0.07),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 16),
            const SizedBox(height: 4),
            Text(value,
                style: TextStyle(
                    fontWeight: FontWeight.bold, color: color, fontSize: 13)),
            Text(label,
                style: const TextStyle(fontSize: 10, color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;
  const _DetailRow({required this.label, required this.value, this.valueColor});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('$label: ',
            style: const TextStyle(fontSize: 12, color: Colors.grey)),
        Text(value,
            style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: valueColor)),
      ],
    );
  }
}

// ─── Add Harvest Sheet ─────────────────────────────────────────────────────

class _AddHarvestSheet extends StatefulWidget {
  final List<Crop> availableCrops;
  const _AddHarvestSheet({required this.availableCrops});

  @override
  State<_AddHarvestSheet> createState() => _AddHarvestSheetState();
}

class _AddHarvestSheetState extends State<_AddHarvestSheet> {
  final _formKey = GlobalKey<FormState>();
  late String _cropId;
  final _yieldCtrl = TextEditingController();
  YieldUnit _yieldUnit = YieldUnit.quintal;
  DateTime _harvestDate = DateTime.now();
  String _grade = 'A';
  final _priceCtrl = TextEditingController();
  final _buyerCtrl = TextEditingController();
  final _mspCtrl = TextEditingController();
  bool _showMsp = false;

  @override
  void initState() {
    super.initState();
    _cropId = widget.availableCrops.first.id;
  }

  @override
  void dispose() {
    _yieldCtrl.dispose();
    _priceCtrl.dispose();
    _buyerCtrl.dispose();
    _mspCtrl.dispose();
    super.dispose();
  }

  double? get _totalRevenue {
    final y = double.tryParse(_yieldCtrl.text);
    final p = double.tryParse(_priceCtrl.text);
    if (y != null && p != null) return y * p;
    return null;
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
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Text('Record Harvest & Sale',
                      style: TextStyle(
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
                decoration: const InputDecoration(
                  labelText: 'Crop',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.grass),
                ),
                items: widget.availableCrops
                    .map((c) =>
                        DropdownMenuItem(value: c.id, child: Text(c.name)))
                    .toList(),
                onChanged: (v) => setState(() => _cropId = v!),
              ),
              const SizedBox(height: 14),
              // Yield row
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 2,
                    child: TextFormField(
                      controller: _yieldCtrl,
                      keyboardType: const TextInputType.numberWithOptions(
                          decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'Yield',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.scale),
                      ),
                      onChanged: (_) => setState(() {}),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) return 'Required';
                        if (double.tryParse(v) == null) return 'Invalid';
                        if (double.parse(v) <= 0) return '>0';
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: DropdownButtonFormField<YieldUnit>(
                      value: _yieldUnit,
                      decoration: const InputDecoration(
                        labelText: 'Unit',
                        border: OutlineInputBorder(),
                      ),
                      items: YieldUnit.values
                          .map((u) => DropdownMenuItem(
                              value: u, child: Text(u.displayName)))
                          .toList(),
                      onChanged: (v) => setState(() => _yieldUnit = v!),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              InkWell(
                onTap: _pickDate,
                borderRadius: BorderRadius.circular(8),
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Harvest Date',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.calendar_today),
                  ),
                  child: Text(fmtDate(_harvestDate)),
                ),
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                value: _grade,
                decoration: const InputDecoration(
                  labelText: 'Quality Grade',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.star_outline),
                ),
                items: kQualityGrades
                    .map((g) =>
                        DropdownMenuItem(value: g, child: Text('Grade $g')))
                    .toList(),
                onChanged: (v) => setState(() => _grade = v!),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _priceCtrl,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: 'Sale Price (₹ per ${_yieldUnit.displayName})',
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.currency_rupee),
                ),
                onChanged: (_) => setState(() {}),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Required';
                  if (double.tryParse(v) == null) return 'Invalid';
                  if (double.parse(v) <= 0) return 'Must be > 0';
                  return null;
                },
              ),
              if (_totalRevenue != null)
                Padding(
                  padding: const EdgeInsets.only(top: 6, left: 4),
                  child: Text(
                    'Total Revenue: ${fmtCurrency(_totalRevenue!)}',
                    style: const TextStyle(
                        color: kGreen800, fontWeight: FontWeight.w600),
                  ),
                ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _buyerCtrl,
                decoration: const InputDecoration(
                  labelText: 'Buyer Name (optional)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person_outline),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Switch(
                    value: _showMsp,
                    onChanged: (v) => setState(() => _showMsp = v),
                    activeColor: kGreen800,
                  ),
                  const Text('Compare with MSP'),
                ],
              ),
              if (_showMsp) ...[
                const SizedBox(height: 10),
                TextFormField(
                  controller: _mspCtrl,
                  keyboardType: const TextInputType.numberWithOptions(
                      decimal: true),
                  decoration: InputDecoration(
                    labelText: 'MSP (₹ per ${_yieldUnit.displayName})',
                    border: const OutlineInputBorder(),
                    prefixIcon: const Icon(Icons.policy_outlined),
                  ),
                  validator: (v) {
                    if (!_showMsp) return null;
                    if (v == null || v.trim().isEmpty) return 'Required';
                    if (double.tryParse(v) == null) return 'Invalid';
                    return null;
                  },
                ),
              ],
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _submit,
                  child: const Text('Save Harvest',
                      style: TextStyle(fontSize: 16)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pickDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _harvestDate,
      firstDate: DateTime(2015),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (d != null) setState(() => _harvestDate = d);
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    context.read<AppProvider>().addHarvest(
          cropId: _cropId,
          yieldQty: double.parse(_yieldCtrl.text),
          yieldUnit: _yieldUnit,
          harvestDate: _harvestDate,
          qualityGrade: _grade,
          salePrice: double.parse(_priceCtrl.text),
          buyerName:
              _buyerCtrl.text.trim().isEmpty ? null : _buyerCtrl.text.trim(),
          msp: _showMsp && _mspCtrl.text.isNotEmpty
              ? double.parse(_mspCtrl.text)
              : null,
        );
    Navigator.pop(context);
  }
}

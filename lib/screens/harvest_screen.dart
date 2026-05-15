import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../utils/app_strings.dart';
import '../models/crop.dart';
import '../models/harvest.dart';
import '../providers/app_provider.dart';
import '../utils/constants.dart';

class HarvestScreen extends StatelessWidget {
  const HarvestScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final s = provider.strings;
    return Scaffold(
      appBar: AppBar(title: Text(s.harvestStockTitle)),
      body: provider.crops.isEmpty
          ? Center(
              child: Text(s.addCropFirstHarvest,
                  style: const TextStyle(color: Colors.grey)),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 80),
              children: provider.crops
                  .map((crop) => _CropHarvestSection(
                        crop: crop,
                        provider: provider,
                        strings: s,
                      ))
                  .toList(),
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddHarvestSheet(context, provider),
        icon: const Icon(Icons.add),
        label: Text(s.recordHarvest),
      ),
    );
  }

  void _showAddHarvestSheet(BuildContext context, AppProvider provider) {
    if (provider.crops.isEmpty) return;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _AddHarvestSheet(crops: provider.crops),
    );
  }
}

// ─── Per-crop section ──────────────────────────────────────────────────────

class _CropHarvestSection extends StatelessWidget {
  final Crop crop;
  final AppProvider provider;
  final AppStrings strings;
  const _CropHarvestSection(
      {required this.crop,
      required this.provider,
      required this.strings});

  @override
  Widget build(BuildContext context) {
    final s = strings;
    final harvests = provider.harvestsForCrop(crop.id);
    final sales = provider.salesForCrop(crop.id);
    final harvestedKg = provider.totalHarvestedKg(crop.id);
    final soldKg = provider.totalSoldKg(crop.id);
    final stockKg = provider.stockForCropInKg(crop.id);
    final seasonColor = kSeasonColors[crop.season] ?? kGreen800;

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Header ──────────────────────────────────────────────────
            Row(
              children: [
                Expanded(
                  child: Text(crop.name,
                      style: const TextStyle(
                          fontSize: 17, fontWeight: FontWeight.bold)),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: seasonColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(s.seasonName(crop.season),
                      style: TextStyle(
                          fontSize: 11,
                          color: seasonColor,
                          fontWeight: FontWeight.w600)),
                ),
                const SizedBox(width: 8),
                _StockBadge(stockKg: stockKg, strings: s),
              ],
            ),

            // ── Stock summary row ────────────────────────────────────────
            if (harvests.isNotEmpty) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  _MiniStat(
                      label: s.harvested,
                      value: _fmtKg(harvestedKg),
                      color: kGreen800),
                  const SizedBox(width: 8),
                  _MiniStat(
                      label: s.sold,
                      value: _fmtKg(soldKg),
                      color: kBlue800),
                  const SizedBox(width: 8),
                  _MiniStat(
                      label: s.inStock,
                      value: _fmtKg(stockKg),
                      color: stockKg > 0 ? kAmber700 : Colors.grey),
                ],
              ),
            ],

            // ── Harvests ─────────────────────────────────────────────────
            const SizedBox(height: 8),
            _SectionTile(
              title: s.harvestsCount(harvests.length),
              icon: Icons.agriculture,
              color: kGreen800,
              emptyText: s.noHarvestsYet,
              isEmpty: harvests.isEmpty,
              children: harvests
                  .map((h) => _HarvestRow(
                        harvest: h,
                        strings: s,
                        onDelete: () => provider.deleteHarvest(h.id),
                      ))
                  .toList(),
            ),

            // ── Sales ────────────────────────────────────────────────────
            _SectionTile(
              title: s.salesCount(sales.length),
              icon: Icons.sell_outlined,
              color: kBlue800,
              emptyText: s.noSalesYet,
              isEmpty: sales.isEmpty,
              children: sales
                  .map((sale) => _SaleRow(
                        sale: sale,
                        onDelete: () => provider.deleteSale(sale.id),
                      ))
                  .toList(),
            ),

            // ── Action buttons ───────────────────────────────────────────
            const SizedBox(height: 4),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _showAddHarvestSheet(context, crop),
                    icon: const Icon(Icons.add, size: 16),
                    label: Text(s.addHarvest),
                    style: OutlinedButton.styleFrom(
                        foregroundColor: kGreen800,
                        side: const BorderSide(color: kGreen800)),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: harvests.isEmpty
                        ? null
                        : () => _showAddSaleSheet(context, crop),
                    icon: const Icon(Icons.sell_outlined, size: 16),
                    label: Text(s.sellStock),
                    style: FilledButton.styleFrom(
                        backgroundColor: kBlue800),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showAddHarvestSheet(BuildContext context, Crop preselected) {
    final provider = context.read<AppProvider>();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) =>
          _AddHarvestSheet(crops: provider.crops, initialCropId: preselected.id),
    );
  }

  void _showAddSaleSheet(BuildContext context, Crop preselected) {
    final provider = context.read<AppProvider>();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _AddSaleSheet(
          crops: provider.crops,
          initialCropId: preselected.id,
          provider: provider),
    );
  }
}

// ─── Section tile (expandable) ─────────────────────────────────────────────

class _SectionTile extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final String emptyText;
  final bool isEmpty;
  final List<Widget> children;
  const _SectionTile({
    required this.title,
    required this.icon,
    required this.color,
    required this.emptyText,
    required this.isEmpty,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        tilePadding: EdgeInsets.zero,
        childrenPadding: EdgeInsets.zero,
        leading: Icon(icon, color: color, size: 18),
        title: Text(title,
            style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: color)),
        initiallyExpanded: !isEmpty,
        children: isEmpty
            ? [
                Padding(
                  padding: const EdgeInsets.only(left: 8, bottom: 8),
                  child: Text(emptyText,
                      style: const TextStyle(
                          fontSize: 12, color: Colors.grey)),
                )
              ]
            : children,
      ),
    );
  }
}

// ─── Row widgets ───────────────────────────────────────────────────────────

class _HarvestRow extends StatelessWidget {
  final Harvest harvest;
  final VoidCallback onDelete;
  final AppStrings strings;
  const _HarvestRow(
      {required this.harvest,
      required this.onDelete,
      required this.strings});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.only(left: 8, right: 0),
      dense: true,
      title: Text(
          '${harvest.qty} ${strings.unitName(harvest.unit)}  •  ${strings.grade(harvest.qualityGrade)}',
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
      subtitle: Text(fmtDate(harvest.date),
          style: const TextStyle(fontSize: 11, color: Colors.grey)),
      trailing: IconButton(
        onPressed: onDelete,
        icon: const Icon(Icons.delete_outline, size: 18),
        color: Colors.red,
      ),
    );
  }
}

class _SaleRow extends StatelessWidget {
  final Sale sale;
  final VoidCallback onDelete;
  const _SaleRow({required this.sale, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final isMspBelow = sale.msp != null && sale.pricePerUnit < sale.msp!;
    return ListTile(
      contentPadding: const EdgeInsets.only(left: 8, right: 0),
      dense: true,
      title: Row(
        children: [
          Text(
              '${sale.qty} ${sale.unit.displayName} @ ₹${sale.pricePerUnit.toStringAsFixed(0)}',
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
          if (isMspBelow) ...[
            const SizedBox(width: 4),
            const Icon(Icons.warning_amber, color: kRed700, size: 14),
          ],
        ],
      ),
      subtitle: Text(
          '${fmtDate(sale.date)}${sale.buyerName != null ? '  •  ${sale.buyerName}' : ''}',
          style: const TextStyle(fontSize: 11, color: Colors.grey)),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(fmtCurrency(sale.totalRevenue),
              style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: kBlue800,
                  fontSize: 13)),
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

// ─── Stock badge & mini stat ───────────────────────────────────────────────

class _StockBadge extends StatelessWidget {
  final double stockKg;
  final AppStrings strings;
  const _StockBadge({required this.stockKg, required this.strings});

  @override
  Widget build(BuildContext context) {
    final hasStock = stockKg > 0;
    final color = hasStock ? kAmber700 : Colors.grey;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.inventory_2_outlined, size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            hasStock ? _fmtKg(stockKg) : strings.noStock,
            style: TextStyle(
                fontSize: 11, color: color, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _MiniStat(
      {required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.07),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(value,
                style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: color)),
            Text(label,
                style: const TextStyle(fontSize: 10, color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}

String _fmtKg(double kg) {
  if (kg >= 1000) return '${(kg / 1000).toStringAsFixed(1)} T';
  if (kg >= 100) return '${(kg / 100).toStringAsFixed(1)} Q';
  return '${kg.toStringAsFixed(0)} kg';
}

// ─── Add Harvest Sheet ─────────────────────────────────────────────────────

class _AddHarvestSheet extends StatefulWidget {
  final List<Crop> crops;
  final String? initialCropId;
  const _AddHarvestSheet({required this.crops, this.initialCropId});

  @override
  State<_AddHarvestSheet> createState() => _AddHarvestSheetState();
}

class _AddHarvestSheetState extends State<_AddHarvestSheet> {
  final _formKey = GlobalKey<FormState>();
  late String _cropId;
  final _qtyCtrl = TextEditingController();
  YieldUnit _unit = YieldUnit.quintal;
  DateTime _date = DateTime.now();
  String _grade = 'A';

  @override
  void initState() {
    super.initState();
    _cropId = widget.initialCropId ?? widget.crops.first.id;
  }

  @override
  void dispose() {
    _qtyCtrl.dispose();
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
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(s.recordHarvest,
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
                items: widget.crops
                    .map((c) =>
                        DropdownMenuItem(value: c.id, child: Text(c.name)))
                    .toList(),
                onChanged: (v) => setState(() => _cropId = v!),
              ),
              const SizedBox(height: 14),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 3,
                    child: TextFormField(
                      controller: _qtyCtrl,
                      keyboardType: const TextInputType.numberWithOptions(
                          decimal: true),
                      decoration: InputDecoration(
                        labelText: s.quantity,
                        border: const OutlineInputBorder(),
                        prefixIcon: const Icon(Icons.scale),
                      ),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) return s.validRequired;
                        if (double.tryParse(v) == null) return s.validInvalid;
                        if (double.parse(v) <= 0) return '> 0';
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: DropdownButtonFormField<YieldUnit>(
                      value: _unit,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: s.unit,
                        border: const OutlineInputBorder(),
                      ),
                      items: YieldUnit.values
                          .map((u) => DropdownMenuItem(
                              value: u, child: Text(s.unitName(u))))
                          .toList(),
                      onChanged: (v) => setState(() => _unit = v!),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              InkWell(
                onTap: _pickDate,
                borderRadius: BorderRadius.circular(8),
                child: InputDecorator(
                  decoration: InputDecoration(
                    labelText: s.harvestDate,
                    border: const OutlineInputBorder(),
                    prefixIcon: const Icon(Icons.calendar_today),
                  ),
                  child: Text(fmtDate(_date)),
                ),
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                value: _grade,
                decoration: InputDecoration(
                  labelText: s.qualityGrade,
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.star_outline),
                ),
                items: kQualityGrades
                    .map((g) => DropdownMenuItem(
                        value: g, child: Text(s.grade(g))))
                    .toList(),
                onChanged: (v) => setState(() => _grade = v!),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _submit,
                  child: Text(s.saveHarvest,
                      style: const TextStyle(fontSize: 16)),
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
      initialDate: _date,
      firstDate: DateTime(2015),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (d != null) setState(() => _date = d);
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    context.read<AppProvider>().addHarvest(
          cropId: _cropId,
          qty: double.parse(_qtyCtrl.text),
          unit: _unit,
          date: _date,
          qualityGrade: _grade,
        );
    Navigator.pop(context);
  }
}

// ─── Add Sale Sheet ────────────────────────────────────────────────────────

class _AddSaleSheet extends StatefulWidget {
  final List<Crop> crops;
  final String initialCropId;
  final AppProvider provider;
  const _AddSaleSheet(
      {required this.crops,
      required this.initialCropId,
      required this.provider});

  @override
  State<_AddSaleSheet> createState() => _AddSaleSheetState();
}

class _AddSaleSheetState extends State<_AddSaleSheet> {
  final _formKey = GlobalKey<FormState>();
  late String _cropId;
  final _qtyCtrl = TextEditingController();
  YieldUnit _unit = YieldUnit.quintal;
  final _priceCtrl = TextEditingController();
  final _buyerCtrl = TextEditingController();
  final _mspCtrl = TextEditingController();
  DateTime _date = DateTime.now();
  bool _showMsp = false;

  @override
  void initState() {
    super.initState();
    _cropId = widget.initialCropId;
  }

  @override
  void dispose() {
    _qtyCtrl.dispose();
    _priceCtrl.dispose();
    _buyerCtrl.dispose();
    _mspCtrl.dispose();
    super.dispose();
  }

  double? get _totalRevenue {
    final q = double.tryParse(_qtyCtrl.text);
    final p = double.tryParse(_priceCtrl.text);
    if (q != null && p != null) return q * p;
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.provider.strings;
    final stockKg = widget.provider.stockForCropInKg(_cropId);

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
                  Text(s.recordSale,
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
                items: widget.crops
                    .map((c) =>
                        DropdownMenuItem(value: c.id, child: Text(c.name)))
                    .toList(),
                onChanged: (v) => setState(() => _cropId = v!),
              ),
              const SizedBox(height: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: kAmber700.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: kAmber700.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.inventory_2_outlined,
                        size: 16, color: kAmber700),
                    const SizedBox(width: 8),
                    Text(
                      '${s.availableStock}: ${_fmtKg(stockKg)}',
                      style: const TextStyle(
                          fontSize: 13,
                          color: kAmber700,
                          fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 3,
                    child: TextFormField(
                      controller: _qtyCtrl,
                      keyboardType: const TextInputType.numberWithOptions(
                          decimal: true),
                      decoration: InputDecoration(
                        labelText: s.quantity,
                        border: const OutlineInputBorder(),
                        prefixIcon: const Icon(Icons.scale),
                      ),
                      onChanged: (_) => setState(() {}),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) return s.validRequired;
                        if (double.tryParse(v) == null) return s.validInvalid;
                        if (double.parse(v) <= 0) return '> 0';
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: DropdownButtonFormField<YieldUnit>(
                      value: _unit,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: s.unit,
                        border: const OutlineInputBorder(),
                      ),
                      items: YieldUnit.values
                          .map((u) => DropdownMenuItem(
                              value: u, child: Text(s.unitName(u))))
                          .toList(),
                      onChanged: (v) => setState(() => _unit = v!),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _priceCtrl,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: s.pricePerUnit(s.unitName(_unit)),
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.currency_rupee),
                ),
                onChanged: (_) => setState(() {}),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return s.validRequired;
                  if (double.tryParse(v) == null) return s.validInvalid;
                  if (double.parse(v) <= 0) return s.validPositive;
                  return null;
                },
              ),
              if (_totalRevenue != null)
                Padding(
                  padding: const EdgeInsets.only(top: 6, left: 4),
                  child: Text(
                    '${s.totalRevenueLabel}: ${fmtCurrency(_totalRevenue!)}',
                    style: const TextStyle(
                        color: kGreen800, fontWeight: FontWeight.w600),
                  ),
                ),
              const SizedBox(height: 14),
              InkWell(
                onTap: _pickDate,
                borderRadius: BorderRadius.circular(8),
                child: InputDecorator(
                  decoration: InputDecoration(
                    labelText: s.saleDate,
                    border: const OutlineInputBorder(),
                    prefixIcon: const Icon(Icons.calendar_today),
                  ),
                  child: Text(fmtDate(_date)),
                ),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _buyerCtrl,
                decoration: InputDecoration(
                  labelText: s.buyerNameOptional,
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.person_outline),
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
                  Text(s.compareWithMsp),
                ],
              ),
              if (_showMsp) ...[
                const SizedBox(height: 10),
                TextFormField(
                  controller: _mspCtrl,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: s.mspPerUnit(s.unitName(_unit)),
                    border: const OutlineInputBorder(),
                    prefixIcon: const Icon(Icons.policy_outlined),
                  ),
                  validator: (v) {
                    if (!_showMsp) return null;
                    if (v == null || v.trim().isEmpty) return s.validRequired;
                    if (double.tryParse(v) == null) return s.validInvalid;
                    return null;
                  },
                ),
              ],
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _submit,
                  child: Text(s.recordSale,
                      style: const TextStyle(fontSize: 16)),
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
      initialDate: _date,
      firstDate: DateTime(2015),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (d != null) setState(() => _date = d);
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    context.read<AppProvider>().addSale(
          cropId: _cropId,
          qty: double.parse(_qtyCtrl.text),
          unit: _unit,
          pricePerUnit: double.parse(_priceCtrl.text),
          date: _date,
          buyerName:
              _buyerCtrl.text.trim().isEmpty ? null : _buyerCtrl.text.trim(),
          msp: _showMsp && _mspCtrl.text.isNotEmpty
              ? double.parse(_mspCtrl.text)
              : null,
        );
    Navigator.pop(context);
  }
}

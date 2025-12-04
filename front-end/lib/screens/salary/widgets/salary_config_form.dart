import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../utils/app_theme.dart';
import '../models/salary_config_model.dart';
import '../provider/salary_config_provider.dart';

class SalaryConfigForm extends StatefulWidget {
  final SalaryConfig? config;
  final BuildContext parentContext;

  const SalaryConfigForm({
    Key? key,
    this.config,
    required this.parentContext,
  }) : super(key: key);

  @override
  State<SalaryConfigForm> createState() => _SalaryConfigFormState();
}

class _SalaryConfigFormState extends State<SalaryConfigForm> {
  late EmployeeGroup _selectedGroup;
  late TextEditingController _baseSalaryController;
  late List<Allowance> _allowances;
  late List<Deduction> _deductions;

  @override
  void initState() {
    super.initState();
    if (widget.config != null) {
      _selectedGroup = widget.config!.group;
      _baseSalaryController = TextEditingController(
          text: widget.config!.baseSalaryPerHour.toString());
      _allowances = List.from(widget.config!.allowances);
      _deductions = List.from(widget.config!.deductions);
    } else {
      _selectedGroup = EmployeeGroup.receptionist;
      _baseSalaryController = TextEditingController();
      _allowances = [];
      _deductions = [];
    }
  }

  @override
  void dispose() {
    _baseSalaryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.9,
      maxChildSize: 0.95,
      minChildSize: 0.5,
      builder: (context, scrollController) => SingleChildScrollView(
        controller: scrollController,
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: _buildFormContent(),
        ),
      ),
    );
  }

  List<Widget> _buildFormContent() {
    return [
      // Header
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            widget.config == null
                ? 'Tạo cấu hình lương mới'
                : 'Chỉnh sửa cấu hình lương',
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
      const SizedBox(height: 20),

      // Employee Group
      const Text('Nhóm nhân viên',
          style: TextStyle(fontWeight: FontWeight.bold)),
      const SizedBox(height: 8),
      DropdownButtonFormField<EmployeeGroup>(
        value: _selectedGroup,
        items: EmployeeGroup.values
            .map((g) => DropdownMenuItem(
                  value: g,
                  child: Text(g.label),
                ))
            .toList(),
        onChanged: (value) {
          if (value != null) {
            setState(() => _selectedGroup = value);
          }
        },
        decoration: InputDecoration(
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
      const SizedBox(height: 20),

      // Base Salary
      const Text('Lương cứng (đ/giờ)',
          style: TextStyle(fontWeight: FontWeight.bold)),
      const SizedBox(height: 8),
      TextField(
        controller: _baseSalaryController,
        keyboardType: TextInputType.number,
        decoration: InputDecoration(
          hintText: 'Nhập lương cứng',
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
      const SizedBox(height: 20),

      // Allowances
      _buildAllowancesSection(),
      const SizedBox(height: 20),

      // Deductions
      _buildDeductionsSection(),
      const SizedBox(height: 24),

      // Action Buttons
      Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Hủy'),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ElevatedButton(
              onPressed: _saveConfig,
              style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor),
              child: const Text('Lưu'),
            ),
          ),
        ],
      ),
      const SizedBox(height: 20),
    ];
  }

  Widget _buildAllowancesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Phụ cấp',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            ElevatedButton.icon(
              onPressed: _showAddAllowanceDialog,
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Thêm'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.successColor,
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _allowances.isEmpty
            ? Text('Chưa có phụ cấp', style: TextStyle(color: Colors.grey[500]))
            : Column(
                children:
                    _allowances.map((a) => _buildAllowanceItem(a)).toList(),
              ),
      ],
    );
  }

  Widget _buildDeductionsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Giảm trừ',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            ElevatedButton.icon(
              onPressed: _showAddDeductionDialog,
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Thêm'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.warningColor,
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _deductions.isEmpty
            ? Text('Chưa có giảm trừ',
                style: TextStyle(color: Colors.grey[500]))
            : Column(
                children:
                    _deductions.map((d) => _buildDeductionItem(d)).toList(),
              ),
      ],
    );
  }

  Widget _buildAllowanceItem(Allowance allowance) {
    return Container(
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[300]!),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(allowance.name,
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                if (allowance.description != null)
                  Text(allowance.description!,
                      style: TextStyle(fontSize: 12, color: Colors.grey[600])),
              ],
            ),
          ),
          Text('${allowance.amount.toStringAsFixed(0)}đ',
              style: const TextStyle(fontWeight: FontWeight.bold)),
          IconButton(
            icon:
                const Icon(Icons.delete, color: AppTheme.errorColor, size: 18),
            onPressed: () => setState(() => _allowances.remove(allowance)),
            constraints: const BoxConstraints(minWidth: 30, minHeight: 30),
            padding: EdgeInsets.zero,
          ),
        ],
      ),
    );
  }

  Widget _buildDeductionItem(Deduction deduction) {
    return Container(
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[300]!),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(deduction.name,
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                if (deduction.description != null)
                  Text(deduction.description!,
                      style: TextStyle(fontSize: 12, color: Colors.grey[600])),
              ],
            ),
          ),
          Text('${deduction.amount.toStringAsFixed(0)}đ',
              style: const TextStyle(fontWeight: FontWeight.bold)),
          IconButton(
            icon:
                const Icon(Icons.delete, color: AppTheme.errorColor, size: 18),
            onPressed: () => setState(() => _deductions.remove(deduction)),
            constraints: const BoxConstraints(minWidth: 30, minHeight: 30),
            padding: EdgeInsets.zero,
          ),
        ],
      ),
    );
  }

  void _showAddAllowanceDialog() {
    final nameController = TextEditingController();
    final amountController = TextEditingController();
    final descController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Thêm phụ cấp'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                hintText: 'Tên phụ cấp (ăn, chuyên môn, ca tối...)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: amountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                hintText: 'Số tiền phụ cấp (đ)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: descController,
              decoration: const InputDecoration(
                hintText: 'Mô tả (không bắt buộc)',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () {
              if (nameController.text.isNotEmpty &&
                  amountController.text.isNotEmpty) {
                setState(() {
                  _allowances.add(Allowance(
                    id: DateTime.now().millisecondsSinceEpoch.toString(),
                    name: nameController.text,
                    amount: double.parse(amountController.text),
                    description: descController.text.isEmpty
                        ? null
                        : descController.text,
                  ));
                });
                Navigator.pop(ctx);
              }
            },
            child: const Text('Thêm'),
          ),
        ],
      ),
    );
  }

  void _showAddDeductionDialog() {
    final nameController = TextEditingController();
    final amountController = TextEditingController();
    final descController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Thêm giảm trừ'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                hintText: 'Tên giảm trừ (phạt, nghỉ không phép...)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: amountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                hintText: 'Số tiền giảm trừ (đ)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: descController,
              decoration: const InputDecoration(
                hintText: 'Mô tả (không bắt buộc)',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () {
              if (nameController.text.isNotEmpty &&
                  amountController.text.isNotEmpty) {
                setState(() {
                  _deductions.add(Deduction(
                    id: DateTime.now().millisecondsSinceEpoch.toString(),
                    name: nameController.text,
                    amount: double.parse(amountController.text),
                    description: descController.text.isEmpty
                        ? null
                        : descController.text,
                  ));
                });
                Navigator.pop(ctx);
              }
            },
            child: const Text('Thêm'),
          ),
        ],
      ),
    );
  }

  void _saveConfig() async {
    if (_baseSalaryController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng nhập lương cứng')),
      );
      return;
    }

    final config = SalaryConfig(
      id: widget.config?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      group: _selectedGroup,
      baseSalaryPerHour: double.parse(_baseSalaryController.text),
      allowances: _allowances,
      deductions: _deductions,
      createdAt: widget.config?.createdAt ?? DateTime.now(),
      updatedAt: DateTime.now(),
      isActive: widget.config?.isActive ?? true,
    );

    final provider = context.read<SalaryConfigProvider>();
    try {
      if (widget.config == null) {
        await provider.createConfig(config);
      } else {
        await provider.updateConfig(config.id, config);
      }
      if (mounted) Navigator.pop(context);
      ScaffoldMessenger.of(widget.parentContext).showSnackBar(
        const SnackBar(
          content: Text('Lưu cấu hình thành công'),
          backgroundColor: AppTheme.successColor,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text('Lỗi: $e'), backgroundColor: AppTheme.errorColor),
      );
    }
  }
}

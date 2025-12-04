import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../salary/models/salary_model.dart';
import '../../salary/provider/salary_provider.dart';
import '../../../utils/app_theme.dart';

class SalaryEditDialog extends StatefulWidget {
  final SalaryRecord salary;

  const SalaryEditDialog({Key? key, required this.salary}) : super(key: key);

  @override
  State<SalaryEditDialog> createState() => _SalaryEditDialogState();
}

class _SalaryEditDialogState extends State<SalaryEditDialog> {
  late TextEditingController _baseController;
  late TextEditingController _commissionController;
  late TextEditingController _bonusController;
  late TextEditingController _allowanceController;
  late TextEditingController _penaltyController;
  late TextEditingController _kpiController;

  @override
  void initState() {
    super.initState();
    final s = widget.salary;
    _baseController =
        TextEditingController(text: s.baseSalary.toStringAsFixed(0));
    _commissionController =
        TextEditingController(text: s.commission.toStringAsFixed(0));
    _bonusController = TextEditingController(text: s.bonus.toStringAsFixed(0));
    _allowanceController =
        TextEditingController(text: s.allowance.toStringAsFixed(0));
    _penaltyController =
        TextEditingController(text: s.penalty.toStringAsFixed(0));
    _kpiController = TextEditingController(text: s.kpiBonus.toStringAsFixed(0));
  }

  @override
  void dispose() {
    _baseController.dispose();
    _commissionController.dispose();
    _bonusController.dispose();
    _allowanceController.dispose();
    _penaltyController.dispose();
    _kpiController.dispose();
    super.dispose();
  }

  double _parse(String value) {
    try {
      return double.parse(value.replaceAll(',', ''));
    } catch (_) {
      return 0.0;
    }
  }

  double _calculatePreviewTotal() {
    final base = _parse(_baseController.text);
    final commission = _parse(_commissionController.text);
    final bonus = _parse(_bonusController.text);
    final allowance = _parse(_allowanceController.text);
    final penalty = _parse(_penaltyController.text);
    final kpi = _parse(_kpiController.text);

    final effRate = (widget.salary.workDays /
            (widget.salary.totalDays == 0 ? 1 : widget.salary.totalDays))
        .clamp(0.0, 1.0);
    final adjustedBase = base * effRate;
    final adjustedCommission = commission * effRate;

    return adjustedBase +
        adjustedCommission +
        bonus +
        allowance +
        kpi -
        penalty -
        widget.salary.deduction;
  }

  Future<void> _onSave() async {
    if (widget.salary.isLocked) return;
    final updates = {
      'baseSalary': _parse(_baseController.text),
      'commission': _parse(_commissionController.text),
      'bonus': _parse(_bonusController.text),
      'allowance': _parse(_allowanceController.text),
      'penalty': _parse(_penaltyController.text),
      'kpiBonus': _parse(_kpiController.text),
    };

    try {
      await context
          .read<SalaryProvider>()
          .editSalaryFields(widget.salary.id, updates);
      if (mounted) Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: const Text('Lưu thay đổi thành công'),
            backgroundColor: AppTheme.successColor),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text('Lỗi khi lưu: $e'),
            backgroundColor: AppTheme.errorColor),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final locked = widget.salary.isLocked;

    return Padding(
      padding: MediaQuery.of(context).viewInsets,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Row(
              children: [
                const Expanded(
                  child: Text('Chỉnh sửa lương',
                      style:
                          TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                ),
                if (locked)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text('Đã khoá',
                        style: TextStyle(color: Colors.grey, fontSize: 12)),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            _buildNumberField('Lương cơ bản', _baseController,
                enabled: !locked),
            _buildNumberField('Hoa hồng', _commissionController,
                enabled: !locked),
            _buildNumberField('Thưởng', _bonusController, enabled: !locked),
            _buildNumberField('Phụ cấp', _allowanceController,
                enabled: !locked),
            _buildNumberField('Phạt', _penaltyController, enabled: !locked),
            _buildNumberField('Thưởng KPI', _kpiController, enabled: !locked),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Tổng dự kiến', style: TextStyle(color: Colors.grey[700])),
                Text('${_calculatePreviewTotal().toStringAsFixed(0)}đ',
                    style: const TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 12),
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
                    onPressed: locked ? null : _onSave,
                    child: const Text('Lưu'),
                    style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryColor),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Widget _buildNumberField(String label, TextEditingController controller,
      {bool enabled = true}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: TextFormField(
        controller: controller,
        enabled: enabled,
        keyboardType: TextInputType.number,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        ),
        onChanged: (_) => setState(() {}),
      ),
    );
  }
}

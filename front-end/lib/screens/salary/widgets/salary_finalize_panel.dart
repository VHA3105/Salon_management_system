import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../salary/models/salary_model.dart';
import '../../salary/provider/salary_provider.dart';
import '../../../utils/app_theme.dart';

class SalaryFinalizePanel extends StatefulWidget {
  const SalaryFinalizePanel({Key? key}) : super(key: key);

  @override
  State<SalaryFinalizePanel> createState() => _SalaryFinalizePanelState();
}

class _SalaryFinalizePanelState extends State<SalaryFinalizePanel> {
  final Set<String> _selected = {};

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SalaryProvider>();
    final records = provider.salaries;

    return Container(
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
                  borderRadius: BorderRadius.circular(2))),
          const SizedBox(height: 8),
          const Text('Chốt lương - Chọn bản ghi để chốt',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 12),
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 320),
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: records.length,
              itemBuilder: (context, index) {
                final r = records[index];
                final disabled = r.isLocked ||
                    r.payrollStatus == PayrollStatus.finalized ||
                    r.payrollStatus == PayrollStatus.locked;
                return CheckboxListTile(
                  value: _selected.contains(r.id),
                  onChanged: disabled
                      ? null
                      : (v) {
                          setState(() {
                            if (v == true)
                              _selected.add(r.id);
                            else
                              _selected.remove(r.id);
                          });
                        },
                  title: Text(r.employeeName),
                  subtitle:
                      Text('${r.role} • ${r.totalSalary.toStringAsFixed(0)}đ'),
                  secondary: disabled ? const Icon(Icons.lock) : null,
                );
              },
            ),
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
                  onPressed: _selected.isEmpty ? null : _onFinalizeSelected,
                  child: Text('Chốt (${_selected.length})'),
                  style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryColor),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Future<void> _onFinalizeSelected() async {
    if (_selected.isEmpty) return;
    final provider = context.read<SalaryProvider>();
    try {
      await provider.batchFinalizeSalaries(_selected.toList());
      if (mounted) Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text('Đã chốt ${_selected.length} bản ghi'),
            backgroundColor: AppTheme.successColor),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Lỗi: $e'), backgroundColor: AppTheme.errorColor));
    }
  }
}

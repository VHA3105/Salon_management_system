import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:management/screens/Cash/cash_fund_provider.dart';
import 'package:management/screens/Cash/cash_fund_model.dart';

class CashFundDetailScreen extends StatefulWidget {
  final CashDrawer? currentShift;

  const CashFundDetailScreen({super.key, this.currentShift});

  @override
  State<CashFundDetailScreen> createState() => _CashFundDetailScreenState();
}

class _CashFundDetailScreenState extends State<CashFundDetailScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _amountController;

  @override
  void initState() {
    super.initState();
    _amountController = TextEditingController(
      text: widget.currentShift?.firstShift?.toString() ?? '',
    );
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _saveShift(CashDrawerProvider provider) async {
    if (!_formKey.currentState!.validate()) return;

    final amount = double.tryParse(_amountController.text) ?? 0;

    bool success = widget.currentShift?.isOpen == true
        ? await provider.closeShift(amount)
        : await provider.openShift(amount);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(success ? "Thành công" : "Thất bại"),
        backgroundColor: success ? Colors.green : Colors.red,
      ),
    );

    if (success) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final shift = widget.currentShift;

    if (shift == null) {
      return const Scaffold(
        body: Center(child: Text("Không có dữ liệu")),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(shift.isOpen ? "Chốt ca tiền mặt" : "Mở ca tiền mặt"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Consumer<CashDrawerProvider>(
          builder: (context, provider, child) {
            return Form(
              key: _formKey,
              child: ListView(
                children: [
                  // Số dư hiện tại
                  Card(
                    child: ListTile(
                      title: const Text("Số dư hiện tại"),
                      trailing: Text("${shift.currentBalance}đ"),
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Tổng thu
                  Card(
                    child: ListTile(
                      title: const Text("Tổng Thu"),
                      trailing: Text("${shift.totalIncome}đ",
                          style: const TextStyle(color: Colors.green)),
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Tổng chi
                  Card(
                    child: ListTile(
                      title: const Text("Tổng Chi"),
                      trailing: Text("${shift.totalExpense}đ",
                          style: const TextStyle(color: Colors.red)),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Nhập số tiền mở/ chốt ca
                  TextFormField(
                    controller: _amountController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: shift.isOpen
                          ? "Tiền thực tế chốt ca"
                          : "Tiền lẻ mở ca",
                      border: const OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return "Vui lòng nhập số tiền";
                      }
                      if (double.tryParse(value) == null) {
                        return "Số tiền không hợp lệ";
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // Danh sách giao dịch
                  const Text(
                    "Giao dịch",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  ...shift.transactions.map((tx) {
                    final isIncome = tx['type'] == 'income';
                    return Card(
                      child: ListTile(
                        leading: Icon(
                          isIncome ? Icons.arrow_downward : Icons.arrow_upward,
                          color: isIncome ? Colors.green : Colors.red,
                        ),
                        title: Text(tx['category'] ?? ""),
                        subtitle: Text(tx['note'] ?? ""),
                        trailing: Text(
                          "${isIncome ? '+' : '-'}${tx['amount']}đ",
                          style: TextStyle(
                              color: isIncome ? Colors.green : Colors.red),
                        ),
                      ),
                    );
                  }).toList(),

                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => _saveShift(provider),
                      child: Text(shift.isOpen ? "Chốt ca" : "Mở ca"),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import '../../utils/app_theme.dart';
import '../../utils/constants.dart';
import '../../widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:management/screens/Cash/cash_fund_provider.dart';
import 'package:management/screens/Cash/cash_fund_model.dart';
import 'package:management/screens/Cash/cash_fund_detail.dart';

class CashFundScreen extends StatefulWidget {
  const CashFundScreen({super.key});

  @override
  State<CashFundScreen> createState() => _CashFundScreenState();
}

class _CashFundScreenState extends State<CashFundScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() =>
        Provider.of<CashDrawerProvider>(context, listen: false)
            .fetchCurrentShift());
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<CashDrawerProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading || provider.currentShift == null) {
          return const Scaffold(
              body: Center(child: CircularProgressIndicator()));
        }

        final shift = provider.currentShift!;

        return Scaffold(
          appBar: AppBar(title: const Text("Quỹ tiền mặt")),
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Text("Số dư hiện tại: ${shift.currentBalance}đ"),
                Text("Tổng Thu: ${shift.totalIncome}đ"),
                Text("Tổng Chi: ${shift.totalExpense}đ"),
                const SizedBox(height: 16),
                Expanded(
                  child: ListView.builder(
                    itemCount: shift.transactions.length,
                    itemBuilder: (context, index) {
                      final tx = shift.transactions[index];
                      return ListTile(
                        title: Text(tx['category'] ?? ""),
                        subtitle: Text(tx['note'] ?? ""),
                        trailing: Text(
                          "${tx['amount']}đ",
                          style: TextStyle(
                              color: tx['type'] == 'income'
                                  ? Colors.green
                                  : Colors.red),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _showShiftDialog(provider, shift.isOpen),
            icon: const Icon(Icons.add),
            label: Text(shift.isOpen ? "Chốt ca" : "Mở ca"),
          ),
        );
      },
    );
  }

  void _showShiftDialog(CashDrawerProvider provider, bool isOpen) {
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(isOpen ? "Chốt ca" : "Mở ca"),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: isOpen ? "Nhập số tiền thực tế" : "Nhập tiền lẻ mở ca",
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Hủy")),
          ElevatedButton(
            onPressed: () async {
              final amount = double.tryParse(controller.text) ?? 0;
              bool success = isOpen
                  ? await provider.closeShift(amount)
                  : await provider.openShift(amount);

              Navigator.pop(context);

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(success ? "Thành công" : "Thất bại"),
                  backgroundColor: success ? Colors.green : Colors.red,
                ),
              );
            },
            child: const Text("Xác nhận"),
          ),
        ],
      ),
    );
  }
}

// lib/screens/cash/cash_main_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../widgets/custom_card.dart';
import 'cash_provider.dart';
import 'cash_model.dart';

class CashMainScreen extends StatefulWidget {
  const CashMainScreen({Key? key}) : super(key: key);

  @override
  State<CashMainScreen> createState() => _CashMainScreenState();
}

class _CashMainScreenState extends State<CashMainScreen> {
  @override
  void initState() {
    super.initState();
    // Khởi tạo dữ liệu mẫu
    Future.microtask(() {
      final provider = Provider.of<CashProvider>(context, listen: false);
      if (provider.cashSummary == null) {
        provider.initializeSampleData();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Quản lý tiền mặt'),
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.point_of_sale), text: 'Thu ngân'),
              Tab(icon: Icon(Icons.history), text: 'Giao dịch'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildCashierTab(context),
            _buildTransactionsTab(context),
          ],
        ),
        floatingActionButton: Consumer<CashProvider>(
          builder: (context, provider, child) {
            final shift = provider.cashSummary?.currentShift;

            return FloatingActionButton.extended(
              onPressed: () => _showQuickActions(context, shift),
              icon: const Icon(Icons.add),
              label: const Text('Giao dịch'),
            );
          },
        ),
      ),
    );
  }

  Widget _buildCashierTab(BuildContext context) {
    return Consumer<CashProvider>(
      builder: (context, provider, child) {
        final summary = provider.cashSummary;
        if (summary == null) {
          return const Center(child: CircularProgressIndicator());
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // Thông tin ca làm việc
              CustomCard(
                child: ListTile(
                  leading: Icon(
                    summary.currentShift?.isOpen == true
                        ? Icons.check_circle
                        : Icons.lock,
                    color: summary.currentShift?.isOpen == true
                        ? Colors.green
                        : Colors.grey,
                  ),
                  title: Text(
                    summary.currentShift?.isOpen == true
                        ? 'Đang mở ca'
                        : 'Chưa mở ca',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: summary.currentShift?.isOpen == true
                      ? Text(
                          'Mở lúc: ${_formatTime(summary.currentShift!.openTime)}')
                      : const Text('Vui lòng mở ca để bắt đầu'),
                  trailing: summary.currentShift?.isOpen == true
                      ? ElevatedButton(
                          onPressed: () => _closeShiftDialog(context),
                          child: const Text('Đóng ca'),
                        )
                      : ElevatedButton(
                          onPressed: () => _openShiftDialog(context),
                          child: const Text('Mở ca'),
                        ),
                ),
              ),
              const SizedBox(height: 16),

              // Số dư hiện tại
              CustomCard(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      const Text(
                        'Số dư hiện tại',
                        style: TextStyle(color: Colors.grey, fontSize: 16),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${_formatCurrency(summary.currentBalance)}',
                        style: const TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          Column(
                            children: [
                              const Text('Tổng thu',
                                  style: TextStyle(color: Colors.grey)),
                              const SizedBox(height: 4),
                              Text(
                                '+${_formatCurrency(summary.totalIncome)}',
                                style: const TextStyle(
                                  color: Colors.green,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          Column(
                            children: [
                              const Text('Tổng chi',
                                  style: TextStyle(color: Colors.grey)),
                              const SizedBox(height: 4),
                              Text(
                                '-${_formatCurrency(summary.totalExpense)}',
                                style: const TextStyle(
                                  color: Colors.red,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Nút hành động nhanh
              const Text(
                'Thao tác nhanh',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                alignment: WrapAlignment.spaceEvenly,
                children: [
                  _buildActionButton(
                    context,
                    icon: Icons.payment,
                    label: 'Thu tiền',
                    color: Colors.green,
                    onTap: () =>
                        Navigator.pushNamed(context, '/receive-payment'),
                  ),
                  _buildActionButton(
                    context,
                    icon: Icons.money_off,
                    label: 'Thối tiền',
                    color: Colors.orange,
                    onTap: () => Navigator.pushNamed(context, '/give-change'),
                  ),
                  _buildActionButton(
                    context,
                    icon: Icons.account_balance_wallet,
                    label: 'Rút tiền',
                    color: Colors.blue,
                    onTap: () =>
                        Navigator.pushNamed(context, '/withdraw-money'),
                  ),
                  _buildActionButton(
                    context,
                    icon: Icons.account_balance,
                    label: 'Nộp tiền',
                    color: Colors.purple,
                    onTap: () => Navigator.pushNamed(context, '/deposit-money'),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTransactionsTab(BuildContext context) {
    return Consumer<CashProvider>(
      builder: (context, provider, child) {
        final transactions = provider.cashSummary?.todayTransactions ?? [];

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: transactions.length,
          itemBuilder: (context, index) {
            final transaction = transactions[index];
            final isIncome = transaction.type == 'income';

            return CustomCard(
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: isIncome
                        ? Colors.green.withOpacity(0.1)
                        : Colors.red.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    _getTransactionIcon(transaction.category),
                    color: isIncome ? Colors.green : Colors.red,
                  ),
                ),
                title: Text(
                  _getTransactionLabel(transaction.category),
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (transaction.customerName != null)
                      Text('KH: ${transaction.customerName}'),
                    if (transaction.note != null)
                      Text('Ghi chú: ${transaction.note}'),
                    Text(_formatTime(transaction.dateTime)),
                  ],
                ),
                trailing: Text(
                  '${isIncome ? '+' : '-'}${_formatCurrency(transaction.amount)}',
                  style: TextStyle(
                    color: isIncome ? Colors.green : Colors.red,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildActionButton(
    BuildContext context, {
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        width: 100,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  void _showQuickActions(BuildContext context, CashShift? shift) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.payment, color: Colors.green),
            title: const Text('Thu tiền'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/receive-payment');
            },
          ),
          ListTile(
            leading: const Icon(Icons.money_off, color: Colors.orange),
            title: const Text('Thối tiền'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/give-change');
            },
          ),
          ListTile(
            leading:
                const Icon(Icons.account_balance_wallet, color: Colors.blue),
            title: const Text('Rút tiền'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/withdraw-money');
            },
          ),
          ListTile(
            leading: const Icon(Icons.account_balance, color: Colors.purple),
            title: const Text('Nộp tiền'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/deposit-money');
            },
          ),
        ],
      ),
    );
  }

  void _openShiftDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => OpenShiftDialog(
        onOpen: (amount) {
          final provider = Provider.of<CashProvider>(context, listen: false);
          provider.openShift(amount);
          Navigator.pop(context);
        },
      ),
    );
  }

  void _closeShiftDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => CloseShiftDialog(
        onClose: (amount) {
          final provider = Provider.of<CashProvider>(context, listen: false);
          provider.closeShift(amount);
          Navigator.pop(context);
        },
      ),
    );
  }

  // Helper functions
  String _formatCurrency(double amount) {
    return '${amount.toStringAsFixed(0).replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]}.',
        )} đ';
  }

  String _formatTime(DateTime time) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }

  IconData _getTransactionIcon(String category) {
    switch (category) {
      case 'payment':
        return Icons.payment;
      case 'change':
        return Icons.money_off;
      case 'withdraw':
        return Icons.account_balance_wallet;
      case 'deposit':
        return Icons.account_balance;
      default:
        return Icons.monetization_on;
    }
  }

  String _getTransactionLabel(String category) {
    switch (category) {
      case 'payment':
        return 'Thu tiền thanh toán';
      case 'change':
        return 'Thối tiền';
      case 'withdraw':
        return 'Rút tiền từ két';
      case 'deposit':
        return 'Nộp tiền vào két';
      default:
        return 'Giao dịch khác';
    }
  }
}

// Dialog mở ca
class OpenShiftDialog extends StatefulWidget {
  final Function(double) onOpen;

  const OpenShiftDialog({Key? key, required this.onOpen}) : super(key: key);

  @override
  State<OpenShiftDialog> createState() => _OpenShiftDialogState();
}

class _OpenShiftDialogState extends State<OpenShiftDialog> {
  final TextEditingController _amountController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Mở ca tiền mặt'),
      content: TextFormField(
        controller: _amountController,
        keyboardType: TextInputType.number,
        decoration: const InputDecoration(
          labelText: 'Tiền lẻ mở ca',
          prefixText: '₫ ',
          border: OutlineInputBorder(),
        ),
        validator: (value) {
          if (value == null || value.isEmpty) return 'Vui lòng nhập số tiền';
          if (double.tryParse(value) == null) return 'Số tiền không hợp lệ';
          return null;
        },
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Hủy'),
        ),
        ElevatedButton(
          onPressed: () {
            final amount = double.tryParse(_amountController.text) ?? 0;
            if (amount > 0) {
              widget.onOpen(amount);
            }
          },
          child: const Text('Mở ca'),
        ),
      ],
    );
  }
}

// Dialog đóng ca
class CloseShiftDialog extends StatefulWidget {
  final Function(double) onClose;

  const CloseShiftDialog({Key? key, required this.onClose}) : super(key: key);

  @override
  State<CloseShiftDialog> createState() => _CloseShiftDialogState();
}

class _CloseShiftDialogState extends State<CloseShiftDialog> {
  final TextEditingController _amountController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Đóng ca tiền mặt'),
      content: TextFormField(
        controller: _amountController,
        keyboardType: TextInputType.number,
        decoration: const InputDecoration(
          labelText: 'Tiền thực tế trong két',
          prefixText: '₫ ',
          border: OutlineInputBorder(),
        ),
        validator: (value) {
          if (value == null || value.isEmpty) return 'Vui lòng nhập số tiền';
          if (double.tryParse(value) == null) return 'Số tiền không hợp lệ';
          return null;
        },
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Hủy'),
        ),
        ElevatedButton(
          onPressed: () {
            final amount = double.tryParse(_amountController.text) ?? 0;
            if (amount > 0) {
              widget.onClose(amount);
            }
          },
          child: const Text('Đóng ca'),
        ),
      ],
    );
  }
}

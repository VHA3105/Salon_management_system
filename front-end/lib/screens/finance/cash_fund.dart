import 'package:flutter/material.dart';
import '../../utils/app_theme.dart';
import '../../utils/constants.dart';
import '../../widgets/widgets.dart';

class CashFundScreen extends StatefulWidget {
  const CashFundScreen({Key? key}) : super(key: key);

  @override
  State<CashFundScreen> createState() => _CashFundScreenState();
}

class _CashFundScreenState extends State<CashFundScreen> {
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();

  double _totalIncome = 15000000;
  double _totalExpense = 8000000;
  double _currentBalance = 12000000;

  final List<Map<String, dynamic>> _transactions = [
    {
      'type': 'income',
      'category': 'Dịch vụ',
      'amount': 500000,
      'note': 'Thanh toán dịch vụ #001',
      'time': '14:30',
      'staff': 'Ms. Sarah',
    },
    {
      'type': 'expense',
      'category': 'Nhập hàng',
      'amount': 2000000,
      'note': 'Nhập vật tư tháng 10',
      'time': '13:00',
      'staff': 'Admin',
    },
    {
      'type': 'income',
      'category': 'Dịch vụ',
      'amount': 800000,
      'note': 'Thanh toán dịch vụ #002',
      'time': '11:00',
      'staff': 'Ms. Johnson',
    },
    {
      'type': 'expense',
      'category': 'Tiền lương',
      'amount': 5000000,
      'note': 'Tạm ứng lương nhân viên',
      'time': '09:00',
      'staff': 'Admin',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.scaffoldBackground,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Quỹ tiền mặt',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 24,
          ),
        ),
        centerTitle: false,
        actions: [
          IconButton(
            icon:
                const Icon(Icons.calendar_today, color: AppTheme.primaryColor),
            onPressed: () {
              // Show date picker
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Balance Summary
          Container(
            padding: const EdgeInsets.all(AppConstants.paddingMedium),
            color: Colors.white,
            child: Column(
              children: [
                // Date
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.today, color: AppTheme.primaryColor),
                    const SizedBox(width: 8),
                    Text(
                      'Hôm nay, 15/10/2025',
                      style: AppTheme.headlineSmall.copyWith(
                        color: AppTheme.primaryColor,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Current Balance
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppTheme.primaryColor, Color(0xFF8E24AA)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      const Text(
                        'Số dư hiện tại',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${_currentBalance.toStringAsFixed(0)}đ',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Income/Expense Summary
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppTheme.successColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          children: [
                            const Icon(Icons.arrow_downward,
                                color: AppTheme.successColor, size: 24),
                            const SizedBox(height: 8),
                            const Text(
                              'Thu',
                              style: TextStyle(
                                color: AppTheme.successColor,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${_totalIncome.toStringAsFixed(0)}đ',
                              style: const TextStyle(
                                color: AppTheme.successColor,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppTheme.errorColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          children: [
                            const Icon(Icons.arrow_upward,
                                color: AppTheme.errorColor, size: 24),
                            const SizedBox(height: 8),
                            const Text(
                              'Chi',
                              style: TextStyle(
                                color: AppTheme.errorColor,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${_totalExpense.toStringAsFixed(0)}đ',
                              style: const TextStyle(
                                color: AppTheme.errorColor,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Transaction List
          Padding(
            padding: const EdgeInsets.all(AppConstants.paddingMedium),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Giao dịch hôm nay',
                  style: AppTheme.headlineSmall,
                ),
                Text(
                  '${_transactions.length} giao dịch',
                  style: AppTheme.bodySmall.copyWith(
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(
                horizontal: AppConstants.paddingMedium,
              ),
              itemCount: _transactions.length,
              itemBuilder: (context, index) {
                final transaction = _transactions[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _buildTransactionCard(transaction),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          _showAddTransactionDialog();
        },
        icon: const Icon(Icons.add),
        label: const Text('Thêm giao dịch'),
        backgroundColor: AppTheme.primaryColor,
      ),
    );
  }

  Widget _buildTransactionCard(Map<String, dynamic> transaction) {
    final isIncome = transaction['type'] == 'income';
    final color = isIncome ? AppTheme.successColor : AppTheme.errorColor;
    final icon = isIncome ? Icons.arrow_downward : Icons.arrow_upward;

    return CustomCard(
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  transaction['category'],
                  style: AppTheme.bodyLarge.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  transaction['note'],
                  style: AppTheme.bodySmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(Icons.access_time,
                        size: 12, color: AppTheme.textSecondary),
                    const SizedBox(width: 4),
                    Text(
                      transaction['time'],
                      style: AppTheme.bodySmall.copyWith(
                        color: AppTheme.textSecondary,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(Icons.person, size: 12, color: AppTheme.textSecondary),
                    const SizedBox(width: 4),
                    Text(
                      transaction['staff'],
                      style: AppTheme.bodySmall.copyWith(
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${isIncome ? '+' : '-'}${transaction['amount'].toStringAsFixed(0)}đ',
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showAddTransactionDialog() {
    String selectedType = 'income';
    String selectedCategory = 'Dịch vụ';

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Thêm giao dịch'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Type selector
                    Row(
                      children: [
                        Expanded(
                          child: RadioListTile<String>(
                            title: const Text('Thu'),
                            value: 'income',
                            groupValue: selectedType,
                            onChanged: (value) {
                              setDialogState(() {
                                selectedType = value!;
                                selectedCategory =
                                    value == 'income' ? 'Dịch vụ' : 'Nhập hàng';
                              });
                            },
                            contentPadding: EdgeInsets.zero,
                            dense: true,
                          ),
                        ),
                        Expanded(
                          child: RadioListTile<String>(
                            title: const Text('Chi'),
                            value: 'expense',
                            groupValue: selectedType,
                            onChanged: (value) {
                              setDialogState(() {
                                selectedType = value!;
                                selectedCategory =
                                    value == 'income' ? 'Dịch vụ' : 'Nhập hàng';
                              });
                            },
                            contentPadding: EdgeInsets.zero,
                            dense: true,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Category
                    DropdownButtonFormField<String>(
                      value: selectedCategory,
                      decoration: const InputDecoration(
                        labelText: 'Danh mục',
                        border: OutlineInputBorder(),
                      ),
                      items: (selectedType == 'income'
                              ? ['Dịch vụ', 'Bán hàng', 'Khác']
                              : ['Nhập hàng', 'Tiền lương', 'Chi phí', 'Khác'])
                          .map((cat) => DropdownMenuItem(
                                value: cat,
                                child: Text(cat),
                              ))
                          .toList(),
                      onChanged: (value) {
                        setDialogState(() {
                          selectedCategory = value!;
                        });
                      },
                    ),
                    const SizedBox(height: 16),

                    // Amount
                    CustomTextField(
                      controller: _amountController,
                      labelText: 'Số tiền (đ)',
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 16),

                    // Note
                    CustomTextField(
                      controller: _noteController,
                      labelText: 'Ghi chú',
                      maxLines: 3,
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Hủy'),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (_amountController.text.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Vui lòng nhập số tiền'),
                          backgroundColor: AppTheme.errorColor,
                        ),
                      );
                      return;
                    }

                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Đã thêm giao dịch'),
                        backgroundColor: AppTheme.successColor,
                      ),
                    );
                  },
                  child: const Text('Lưu'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }
}

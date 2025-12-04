import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../utils/app_theme.dart';
import '../salary/models/salary_config_model.dart';
import '../salary/provider/salary_config_provider.dart';
import 'widgets/salary_config_form.dart';

class SalaryConfigScreen extends StatefulWidget {
  const SalaryConfigScreen({Key? key}) : super(key: key);

  @override
  State<SalaryConfigScreen> createState() => _SalaryConfigScreenState();
}

class _SalaryConfigScreenState extends State<SalaryConfigScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SalaryConfigProvider>().initialize();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.scaffoldBackground,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Cấu hình lương',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add, color: AppTheme.primaryColor),
            onPressed: () {
              _showConfigForm(context, null);
            },
          ),
        ],
      ),
      body: Consumer<SalaryConfigProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading && provider.configs.isEmpty) {
            return const Center(
              child: CircularProgressIndicator(color: AppTheme.primaryColor),
            );
          }

          if (provider.errorMessage != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline,
                      size: 48, color: AppTheme.errorColor),
                  const SizedBox(height: 16),
                  Text(provider.errorMessage!),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => provider.initialize(),
                    child: const Text('Thử lại'),
                  ),
                ],
              ),
            );
          }

          if (provider.configs.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.settings_outlined,
                      size: 64, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  Text('Chưa có cấu hình lương', style: AppTheme.headlineSmall),
                  const SizedBox(height: 8),
                  Text('Hãy tạo cấu hình cho nhóm nhân viên',
                      style: AppTheme.bodyMedium),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: () => _showConfigForm(context, null),
                    icon: const Icon(Icons.add),
                    label: const Text('Tạo cấu hình'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryColor,
                    ),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: provider.configs.length,
            itemBuilder: (context, index) {
              final config = provider.configs[index];
              return _buildConfigCard(context, config, provider);
            },
          );
        },
      ),
    );
  }

  Widget _buildConfigCard(
    BuildContext context,
    SalaryConfig config,
    SalaryConfigProvider provider,
  ) {
    String fmt(num v) => v.toDouble().toStringAsFixed(0).replaceAllMapped(
        RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},');

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => _showConfigForm(context, config),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          config.group.label,
                          style: AppTheme.headlineSmall
                              .copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Lương: ${fmt(config.baseSalaryPerHour)}đ/giờ',
                          style: AppTheme.bodyMedium
                              .copyWith(color: Colors.grey[600]),
                        ),
                      ],
                    ),
                  ),
                  Switch(
                    value: config.isActive,
                    onChanged: (value) {
                      provider.toggleConfigStatus(config.id, value);
                    },
                    activeColor: AppTheme.successColor,
                  ),
                ],
              ),
              const Divider(),
              const SizedBox(height: 8),
              // Allowances
              if (config.allowances.isNotEmpty) ...[
                Text('Phụ cấp (${config.allowances.length})',
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Column(
                  children: config.allowances
                      .map((a) => Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(a.name, style: AppTheme.bodySmall),
                              Text('${fmt(a.amount)}đ',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w600)),
                            ],
                          ))
                      .toList(),
                ),
                const SizedBox(height: 12),
              ],
              // Deductions
              if (config.deductions.isNotEmpty) ...[
                Text('Giảm trừ (${config.deductions.length})',
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Column(
                  children: config.deductions
                      .map((d) => Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(d.name, style: AppTheme.bodySmall),
                              Text('${fmt(d.amount)}đ',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w600)),
                            ],
                          ))
                      .toList(),
                ),
              ],
              const SizedBox(height: 12),
              // Action buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _showConfigForm(context, config),
                      icon: const Icon(Icons.edit),
                      label: const Text('Chỉnh sửa'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton.icon(
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: const Text('Xóa cấu hình'),
                          content: Text(
                              'Bạn có chắc muốn xóa cấu hình cho ${config.group.label}?'),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx),
                              child: const Text('Hủy'),
                            ),
                            ElevatedButton(
                              onPressed: () {
                                provider.deleteConfig(config.id);
                                Navigator.pop(ctx);
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppTheme.errorColor,
                              ),
                              child: const Text('Xóa'),
                            ),
                          ],
                        ),
                      );
                    },
                    icon: const Icon(Icons.delete, color: AppTheme.errorColor),
                    label: const Text('Xóa'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.errorColor,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showConfigForm(BuildContext context, SalaryConfig? config) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) =>
          SalaryConfigForm(config: config, parentContext: context),
    );
  }
}

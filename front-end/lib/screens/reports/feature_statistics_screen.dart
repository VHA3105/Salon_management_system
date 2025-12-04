import 'package:flutter/material.dart';
import '../../utils/app_theme.dart';
import '../../utils/constants.dart';
import '../../widgets/custom_card.dart';

class FeatureStatisticsScreen extends StatelessWidget {
  final String title;
  final Map<String, dynamic> data;

  const FeatureStatisticsScreen(
      {Key? key, required this.title, required this.data})
      : super(key: key);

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
        title: Text(
          title,
          style: const TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 24,
          ),
        ),
        centerTitle: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppConstants.paddingMedium),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Period selector
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: AppTheme.primaryLight,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.calendar_today,
                      color: AppTheme.primaryColor),
                  const SizedBox(width: 8),
                  Text('Tháng 10/2025', style: AppTheme.headlineSmall),
                  const SizedBox(width: 8),
                  const Icon(Icons.arrow_drop_down,
                      color: AppTheme.primaryColor),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Metrics summary
            CustomCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Tổng quan ${title.toLowerCase()}',
                      style: AppTheme.headlineSmall),
                  const SizedBox(height: 12),
                  const Divider(),
                  const SizedBox(height: 12),
                  Row(
                    children: _buildMetricWidgets(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Chart placeholder
            CustomCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Xu hướng', style: AppTheme.headlineSmall),
                  const SizedBox(height: 12),
                  const Divider(),
                  const SizedBox(height: 12),
                  Container(
                    height: 180,
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: Text('Biểu đồ mẫu cho $title',
                          style: TextStyle(color: Colors.grey[600])),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Top items / list
            CustomCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Mục nổi bật', style: AppTheme.headlineSmall),
                  const SizedBox(height: 12),
                  const Divider(),
                  const SizedBox(height: 12),
                  ..._buildTopItems(),
                ],
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildMetricWidgets() {
    final List<Widget> widgets = [];
    final metrics = data['metrics'] as Map<String, dynamic>?;
    if (metrics != null) {
      metrics.forEach((label, value) {
        widgets.add(
          Expanded(
            child: Column(
              children: [
                Text(
                  value.toString(),
                  style: TextStyle(
                      color: AppTheme.primaryColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 18),
                ),
                const SizedBox(height: 6),
                Text(
                  label,
                  style: AppTheme.bodySmall.copyWith(color: Colors.grey[700]),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        );
        widgets.add(const SizedBox(width: 12));
      });
      if (widgets.isNotEmpty) widgets.removeLast();
    }
    return widgets;
  }

  List<Widget> _buildTopItems() {
    final items = data['top'] as List<dynamic>?;
    if (items == null || items.isEmpty) {
      return [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Text('Không có dữ liệu',
              style: TextStyle(color: Colors.grey[600])),
        ),
      ];
    }
    return items.map((it) {
      final title = it['title'] ?? it['name'] ?? 'Item';
      final subtitle = it['subtitle'] ?? '';
      final trailing = it['value']?.toString() ?? '';
      return ListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(title, style: AppTheme.bodyMedium),
        subtitle: subtitle.isNotEmpty ? Text(subtitle) : null,
        trailing:
            Text(trailing, style: const TextStyle(fontWeight: FontWeight.bold)),
      );
    }).toList();
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:management/screens/customers/providers/customer_provider.dart';
import 'package:management/screens/customers/customer_detail.dart';

class CustomerListScreen extends StatelessWidget {
  const CustomerListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<CustomerProvider>(context);

    if (provider.customers.isEmpty) {
      provider.loadMockData();
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Danh sách khách hàng'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              decoration: const InputDecoration(
                labelText: 'Tìm kiếm theo tên hoặc số điện thoại',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: provider.search,
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: provider.customers.length,
              itemBuilder: (context, index) {
                final customer = provider.customers[index];
                return ListTile(
                  title: Text(customer.name),
                  subtitle: Text('${customer.phone} - ${customer.source}'),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => CustomerDetailScreen(customer: customer),
                    ),
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.redAccent),
                    onPressed: () => provider.deleteCustomer(customer.id),
                  ),
                );
              },
            ),
          ),
          _buildPagination(provider),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const CustomerDetailScreen()),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildPagination(CustomerProvider provider) {
    final totalPages = provider.totalPages;

    if (totalPages <= 1) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Wrap(
        spacing: 4,
        children: List.generate(totalPages, (index) {
          final page = index + 1;
          final isActive = page == provider.currentPage;
          return ElevatedButton(
            onPressed: () => provider.goToPage(page),
            style: ElevatedButton.styleFrom(
              backgroundColor: isActive ? Colors.deepPurple : Colors.grey[300],
            ),
            child: Text(
              '$page',
              style: TextStyle(
                color: isActive ? Colors.white : Colors.black,
              ),
            ),
          );
        }),
      ),
    );
  }
}

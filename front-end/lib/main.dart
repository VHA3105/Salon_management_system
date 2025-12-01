import 'package:flutter/material.dart';
import 'screens/home/home_screen.dart';
import 'screens/product/product_list_screen.dart';
import 'screens/services/services_screen.dart';
import 'screens/resources/resources_screen.dart';
import 'screens/customers/customers_screen.dart';
import 'screens/shift/shift_list_screen.dart';
import 'screens/users/user_list_screen.dart';

void main() {
  runApp(const ManagementApp());
}

class ManagementApp extends StatelessWidget {
  const ManagementApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Beauty Salon Management',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.deepPurple,
        fontFamily: 'Roboto',
      ),
      initialRoute: '/home',
      routes: {
        '/home': (context) => const HomeScreen(),
        '/services': (context) => const ServicesScreen(),
        '/resources': (context) => const ResourcesScreen(),
        '/customers': (context) => const CustomersScreen(),
        '/users': (context) => const UserListScreen(),
        '/products': (context) => const ProductListScreen(),
        '/shifts': (context) => const ShiftListScreen(),
      },
    );
  }
}

// lib/screens/user_form_screen.dart

import 'package:flutter/material.dart';
import 'package:management/screens/role/role_model.dart';

import 'models/user_model.dart';
import 'services/user_service.dart';

class UserFormScreen extends StatefulWidget {
  final User? user;

  const UserFormScreen({Key? key, this.user}) : super(key: key);

  @override
  _UserFormScreenState createState() => _UserFormScreenState();
}

class _UserFormScreenState extends State<UserFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _service = UserService();

  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;
  late TextEditingController _addressController;
  late TextEditingController _passwordController;

  // Không dùng Controller cho Role nữa, dùng biến lưu ID
  int? _selectedRoleId;

  // Biến để lưu danh sách role lấy từ API
  List<Role> _roles = [];
  bool _isLoadingRoles = true;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.user?.name ?? '');
    _emailController = TextEditingController(text: widget.user?.email ?? '');
    _phoneController = TextEditingController(text: widget.user?.phone ?? '');
    _addressController = TextEditingController(text: widget.user?.diaChi ?? '');
    _passwordController = TextEditingController();

    // Gán giá trị role ban đầu nếu đang edit
    if (widget.user != null) {
      _selectedRoleId = widget.user!.roleId;
    }

    // Gọi API lấy danh sách Role ngay khi vào màn hình
    _fetchRoles();
  }

  Future<void> _fetchRoles() async {
    try {
      final roles = await _service.getRoles();
      setState(() {
        _roles = roles;
        _isLoadingRoles = false;
      });
    } catch (e) {
      setState(() => _isLoadingRoles = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Không thể tải danh sách quyền: $e')),
      );
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _saveUser() async {
    if (!_formKey.currentState!.validate()) return;

    // Kiểm tra xem đã chọn Role chưa
    if (_selectedRoleId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng chọn Vai trò (Role)')),
      );
      return;
    }

    // Logic lưu user giữ nguyên
    final user = User(
      name: _nameController.text,
      email: _emailController.text,
      phone: _phoneController.text,
      diaChi: _addressController.text,
      password:
          _passwordController.text.isNotEmpty ? _passwordController.text : null,
      roleId: _selectedRoleId!, // Lấy ID từ dropdown
    );

    try {
      if (widget.user == null) {
        if (_passwordController.text.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Cần nhập mật khẩu cho user mới')),
          );
          return;
        }
        await _service.createUser(user);
      } else {
        await _service.updateUser(widget.user!.id!, user);
      }
      Navigator.pop(context, true);
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Lỗi: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.user == null ? 'Thêm User Mới' : 'Sửa User'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              // ... Các trường Name, Email, Phone, Address giữ nguyên ...
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Tên'),
                validator: (value) =>
                    value!.isEmpty ? 'Vui lòng nhập tên' : null,
              ),
              TextFormField(
                controller: _emailController,
                decoration: const InputDecoration(labelText: 'Email'),
                validator: (value) =>
                    value!.isEmpty ? 'Vui lòng nhập email' : null,
              ),
              TextFormField(
                controller: _phoneController,
                decoration: const InputDecoration(labelText: 'Số điện thoại'),
              ),
              TextFormField(
                controller: _addressController,
                decoration: const InputDecoration(labelText: 'Địa chỉ'),
              ),

              const SizedBox(height: 16),

              // --- DROPDOWN ROLE ---
              _isLoadingRoles
                  ? const Center(
                      child:
                          CircularProgressIndicator()) // Hiện loading khi chưa có role
                  : DropdownButtonFormField<int>(
                      decoration: const InputDecoration(
                        labelText: 'Vai trò',
                        border: OutlineInputBorder(),
                      ),
                      value: _selectedRoleId,
                      items: _roles.map((Role role) {
                        return DropdownMenuItem<int>(
                          value: role.id,
                          child: Text(role.name),
                        );
                      }).toList(),
                      onChanged: (int? newValue) {
                        setState(() {
                          _selectedRoleId = newValue;
                        });
                      },
                      validator: (value) =>
                          value == null ? 'Vui lòng chọn vai trò' : null,
                    ),

              const SizedBox(height: 16),

              TextFormField(
                controller: _passwordController,
                decoration: InputDecoration(
                    labelText: 'Mật khẩu',
                    hintText:
                        widget.user != null ? 'Để trống nếu không đổi' : null),
                obscureText: true,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _saveUser,
                child: const Text('Lưu thông tin'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

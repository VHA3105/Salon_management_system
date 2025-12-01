import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../utils/app_theme.dart';
import 'appointment.dart';
import 'edit_appointment_screen.dart';
import 'appointment_provider.dart';
import 'appointment_filter.dart'; // Thêm import này
import 'models/appointment_model.dart';
import 'appointment_utils.dart';

class BookingCalendarScreen extends StatefulWidget {
  const BookingCalendarScreen({super.key});

  @override
  _BookingCalendarScreenState createState() => _BookingCalendarScreenState();
}

class _BookingCalendarScreenState extends State<BookingCalendarScreen> {
  int _selectedDayIndex = 3;
  int _selectedViewIndex = 0;
  final AppointmentFilter _filter = AppointmentFilter();
  bool _showActiveFilters = false;

  // Dữ liệu mẫu cho filter dropdowns
  final List<String> _statusOptions = [
    'pending',
    'confirmed',
    'in_progress',
    'completed',
    'cancelled'
  ];

  late List<String> _specialistOptions = [];
  late List<String> _serviceOptions = [];
  late List<String> _roomOptions = [];

  @override
  void initState() {
    super.initState();
    // Load data từ API khi init
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AppointmentProvider>().loadAppointments();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _initializeFilterOptions();
  }

  void _initializeFilterOptions() {
    final provider = context.read<AppointmentProvider>();
    final appointments = provider.appointments;

    // Lấy danh sách KTV từ appointments
    _specialistOptions = [
      'Tất cả KTV',
      ...appointments
          .map((a) => a.ktvName ?? '')
          .where((name) => name.isNotEmpty)
          .toSet()
          .toList(),
    ];

    // Lấy danh sách dịch vụ từ appointments
    _serviceOptions = [
      'Tất cả dịch vụ',
      ...appointments
          .map((a) => a.serviceName ?? '')
          .where((name) => name.isNotEmpty)
          .toSet()
          .toList(),
    ];

    // Lấy danh sách phòng từ appointments
    _roomOptions = [
      'Tất cả phòng',
      ...appointments.map((a) => 'Phòng ${a.resourceId}').toSet().toList(),
    ];
  }

  List<Appointment> get _filteredAppointments {
    final provider = context.read<AppointmentProvider>();

    if (provider.appointments.isEmpty) {
      return [];
    }

    return _filter.applyFilters(provider.appointments);
  }

  // Các hàm navigation cũ
  void _navigateToAppointmentDetailDirect(Appointment appointment) {
    Navigator.pushNamed(
      context,
      '/appointment_detail',
      arguments: {'appointmentId': appointment.id},
    );
  }

  void _navigateToEditAppointment(int appointmentId) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditAppointmentScreen(
          appointmentId: appointmentId,
        ),
      ),
    ).then((_) {
      context.read<AppointmentProvider>().loadAppointments();
    });
  }

  void _navigateToCreateAppointment() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AppointmentScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.scaffoldBackground,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Lịch hẹn',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 24,
          ),
        ),
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: Colors.black),
            onPressed: _showSearchDialog,
          ),
          IconButton(
            icon: const Icon(Icons.filter_list, color: Colors.black),
            onPressed: _showFilterDialog,
          ),
          if (_filter.hasActiveFilters)
            IconButton(
              icon: const Icon(Icons.filter_alt_off, color: Colors.red),
              onPressed: _clearAllFilters,
              tooltip: 'Xóa bộ lọc',
            ),
        ],
      ),
      body: Column(
        children: [
          // Hiển thị active filters
          if (_showActiveFilters && _filter.hasActiveFilters)
            _buildActiveFiltersCard(),

          // View Toggle
          Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.deepPurple[100],
                borderRadius: BorderRadius.circular(30),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedViewIndex = 0),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: _selectedViewIndex == 0
                              ? Theme.of(context).primaryColor
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: const Center(
                          child: Text(
                            'Xem lịch',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedViewIndex = 1),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: _selectedViewIndex == 1
                              ? Theme.of(context).primaryColor
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: const Center(
                          child: Text(
                            'Xem theo ngày',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Date selector
          Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Tháng ${DateTime.now().month}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.calendar_today),
                      onPressed: _selectDate,
                      tooltip: 'Chọn ngày',
                    ),
                    if (_filter.selectedDate != null)
                      IconButton(
                        icon: const Icon(Icons.clear, color: Colors.red),
                        onPressed: _clearDateFilter,
                        tooltip: 'Xóa lọc ngày',
                      ),
                  ],
                ),
              ],
            ),
          ),

          // Week days
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: List.generate(7, (index) {
                  final days = ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'];
                  final now = DateTime.now();
                  final date = DateTime(
                      now.year, now.month, now.day + index - _selectedDayIndex);
                  bool isSelected = index == _selectedDayIndex;
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedDayIndex = index;
                        _filter.selectedDate = date;
                      });
                    },
                    child: Container(
                      width: 45,
                      margin: const EdgeInsets.only(right: 8),
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? Theme.of(context).primaryColor
                            : Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: isSelected
                              ? Colors.transparent
                              : Colors.grey[300]!,
                        ),
                      ),
                      child: Column(
                        children: [
                          Text(
                            days[index],
                            style: TextStyle(
                              color: isSelected ? Colors.white : Colors.black,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${date.day}',
                            style: TextStyle(
                              color: isSelected ? Colors.white : Colors.black,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Appointments List
          Expanded(
            child: Consumer<AppointmentProvider>(
              builder: (context, provider, child) {
                if (provider.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (provider.error != null) {
                  return _buildErrorState(provider.error!);
                }

                final filteredAppointments = _filteredAppointments;

                return filteredAppointments.isEmpty
                    ? _buildEmptyState(provider.appointments.isEmpty)
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        itemCount: filteredAppointments.length,
                        itemBuilder: (context, index) {
                          final appointment = filteredAppointments[index];
                          return Column(
                            children: [
                              _buildAppointmentCard(appointment),
                              const SizedBox(height: 12),
                            ],
                          );
                        },
                      );
              },
            ),
          ),
        ],
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16.0),
        width: double.infinity,
        child: CustomButton(
          text: 'Tạo lịch hẹn mới',
          icon: Icons.add,
          onPressed: _navigateToCreateAppointment,
        ),
      ),
    );
  }

  Widget _buildActiveFiltersCard() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.blue[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue[100]!),
      ),
      child: Row(
        children: [
          const Icon(Icons.filter_alt, color: Colors.blue, size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              _filter.toString(),
              style: const TextStyle(fontSize: 12, color: Colors.blue),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.clear, size: 16, color: Colors.red),
            onPressed: () => setState(() => _showActiveFilters = false),
          ),
        ],
      ),
    );
  }

  Widget _buildAppointmentCard(Appointment appointment) {
    return GestureDetector(
      onTap: () => _navigateToAppointmentDetailDirect(appointment),
      child: CustomCard(
        margin: EdgeInsets.zero,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 4,
              height: 80,
              decoration: BoxDecoration(
                color: AppointmentUtils.getStatusColor(appointment.status),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        _formatTime(appointment.startTime),
                        style: const TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(width: 6),
                      OldStatusBadge(status: appointment.status),
                      const Spacer(),
                      IconButton(
                        icon: const Icon(Icons.more_horiz, size: 18),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(
                          minWidth: 36,
                          minHeight: 36,
                        ),
                        onPressed: () => _showAppointmentOptions(appointment),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  _buildInfoRow(
                    'Khách hàng:',
                    appointment.customerName ??
                        "Customer ${appointment.customerId}",
                  ),
                  _buildInfoRow(
                    'Dịch vụ:',
                    appointment.serviceName ??
                        "Service ${appointment.serviceId}",
                  ),
                  _buildInfoRow('Phòng:', 'Room ${appointment.resourceId}'),
                  if (appointment.ktvName != null)
                    _buildInfoRow('Chuyên viên:', appointment.ktvName!),
                  _buildInfoRow('Ngày:', _formatDate(appointment.startTime)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: RichText(
        text: TextSpan(
          style: const TextStyle(color: Colors.black54, fontSize: 12),
          children: [
            TextSpan(
                text: '$label ',
                style: const TextStyle(fontWeight: FontWeight.w500)),
            TextSpan(text: value),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(bool noDataFromApi) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            noDataFromApi ? Icons.calendar_today : Icons.filter_list,
            size: 80,
            color: Colors.grey[300],
          ),
          const SizedBox(height: 16),
          Text(
            noDataFromApi ? 'Không có lịch hẹn nào' : 'Không tìm thấy kết quả',
            style: const TextStyle(
              color: Colors.grey,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            noDataFromApi
                ? 'Hãy tạo lịch hẹn mới để bắt đầu'
                : 'Thử thay đổi bộ lọc để xem kết quả',
            style: const TextStyle(color: Colors.grey, fontSize: 14),
          ),
          if (!noDataFromApi && _filter.hasActiveFilters)
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: CustomButton(
                text: 'Xóa bộ lọc',
                icon: Icons.clear_all,
                width: 200,
                onPressed: _clearAllFilters,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildErrorState(String error) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 64, color: AppTheme.errorColor),
          const SizedBox(height: 16),
          const Text('Lỗi tải dữ liệu',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(error, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          CustomButton(
            text: 'Thử lại',
            onPressed: () =>
                context.read<AppointmentProvider>().loadAppointments(),
            width: 120,
          ),
        ],
      ),
    );
  }

  // ========== FILTER FUNCTIONS ==========

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _filter.selectedDate ?? DateTime.now(),
      firstDate: DateTime(2023),
      lastDate: DateTime(2025),
    );
    if (picked != null) {
      setState(() {
        _filter.selectedDate = picked;
        _showActiveFilters = true;
      });
    }
  }

  void _clearDateFilter() {
    setState(() {
      _filter.selectedDate = null;
      if (!_filter.hasActiveFilters) _showActiveFilters = false;
    });
  }

  void _clearAllFilters() {
    setState(() {
      _filter.clearAll();
      _showActiveFilters = false;
    });
  }

  void _showSearchDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tìm kiếm lịch hẹn'),
        content: TextField(
          decoration: const InputDecoration(
            hintText: 'Nhập tên khách hàng...',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.search),
          ),
          onChanged: (value) {
            // Implement real-time search
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // Implement search
            },
            child: const Text('Tìm kiếm'),
          ),
        ],
      ),
    );
  }

  void _showFilterDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => FilterBottomSheet(
        filter: _filter,
        statusOptions: _statusOptions,
        specialistOptions: _specialistOptions,
        serviceOptions: _serviceOptions,
        roomOptions: _roomOptions,
        onFilterChanged: () {
          setState(() {
            _showActiveFilters = _filter.hasActiveFilters;
          });
          Navigator.pop(context);
        },
        onClearAll: _clearAllFilters,
      ),
    );
  }

  void _showAppointmentOptions(Appointment appointment) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading:
                  const Icon(Icons.visibility, color: AppTheme.primaryColor),
              title: const Text('Xem chi tiết'),
              onTap: () {
                Navigator.pop(context);
                _navigateToAppointmentDetailDirect(appointment);
              },
            ),
            ListTile(
              leading: const Icon(Icons.edit, color: AppTheme.primaryColor),
              title: const Text('Chỉnh sửa'),
              onTap: () {
                Navigator.pop(context);
                _navigateToEditAppointment(appointment.id);
              },
            ),
            ListTile(
              leading: const Icon(Icons.phone, color: AppTheme.primaryColor),
              title: const Text('Gọi điện'),
              onTap: () {
                Navigator.pop(context);
                // Call customer
              },
            ),
            ListTile(
              leading: const Icon(Icons.cancel, color: AppTheme.errorColor),
              title: const Text('Hủy lịch hẹn'),
              onTap: () {
                Navigator.pop(context);
                _showCancelConfirmation(appointment);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showCancelConfirmation(Appointment appointment) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hủy lịch hẹn'),
        content: Text(
            'Hủy lịch hẹn của ${appointment.customerName ?? "khách hàng"}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Không'),
          ),
          ElevatedButton(
            onPressed: () {
              context.read<AppointmentProvider>().cancel(appointment.id);
              Navigator.pop(context);
            },
            style:
                ElevatedButton.styleFrom(backgroundColor: AppTheme.errorColor),
            child: const Text('Hủy lịch'),
          ),
        ],
      ),
    );
  }

  // Helper functions
  String _formatTime(String dateTime) {
    try {
      final date = DateTime.parse(dateTime);
      return '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    } catch (_) {
      return dateTime;
    }
  }

  String _formatDate(String dateTime) {
    try {
      final date = DateTime.parse(dateTime);
      return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
    } catch (_) {
      return dateTime;
    }
  }
}

// ========== FILTER BOTTOM SHEET ==========

class FilterBottomSheet extends StatefulWidget {
  final AppointmentFilter filter;
  final List<String> statusOptions;
  final List<String> specialistOptions;
  final List<String> serviceOptions;
  final List<String> roomOptions;
  final VoidCallback onFilterChanged;
  final VoidCallback onClearAll;

  const FilterBottomSheet({
    super.key,
    required this.filter,
    required this.statusOptions,
    required this.specialistOptions,
    required this.serviceOptions,
    required this.roomOptions,
    required this.onFilterChanged,
    required this.onClearAll,
  });

  @override
  State<FilterBottomSheet> createState() => _FilterBottomSheetState();
}

class _FilterBottomSheetState extends State<FilterBottomSheet> {
  late AppointmentFilter _tempFilter;

  @override
  void initState() {
    super.initState();
    _tempFilter = AppointmentFilter()
      ..selectedDate = widget.filter.selectedDate
      ..status = widget.filter.status
      ..specialist = widget.filter.specialist
      ..service = widget.filter.service
      ..room = widget.filter.room
      ..customerName = widget.filter.customerName
      ..timeRange = widget.filter.timeRange;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Bộ lọc nâng cao',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Status Filter
          _buildFilterSection(
            title: 'Trạng thái',
            value: _tempFilter.status != null
                ? AppointmentUtils.getStatusText(_tempFilter.status!)
                : 'Tất cả trạng thái',
            options: ['Tất cả trạng thái', ...widget.statusOptions],
            onSelected: (value) {
              setState(() {
                _tempFilter.status =
                    value == 'Tất cả trạng thái' ? null : value;
              });
            },
          ),

          // Specialist Filter
          _buildFilterSection(
            title: 'Chuyên viên',
            value: _tempFilter.specialist ?? 'Tất cả KTV',
            options: widget.specialistOptions,
            onSelected: (value) {
              setState(() {
                _tempFilter.specialist = value == 'Tất cả KTV' ? null : value;
              });
            },
          ),

          // Service Filter
          _buildFilterSection(
            title: 'Dịch vụ',
            value: _tempFilter.service ?? 'Tất cả dịch vụ',
            options: widget.serviceOptions,
            onSelected: (value) {
              setState(() {
                _tempFilter.service = value == 'Tất cả dịch vụ' ? null : value;
              });
            },
          ),

          // Room Filter
          _buildFilterSection(
            title: 'Phòng',
            value: _tempFilter.room ?? 'Tất cả phòng',
            options: widget.roomOptions,
            onSelected: (value) {
              setState(() {
                _tempFilter.room = value == 'Tất cả phòng'
                    ? null
                    : value.replaceAll('Phòng ', '');
              });
            },
          ),

          // Time Range Filter
          _buildTimeRangeFilter(),

          const SizedBox(height: 24),

          // Action Buttons
          Row(
            children: [
              Expanded(
                child: CustomButton(
                  text: 'Xóa tất cả',
                  isOutlined: true,
                  onPressed: () {
                    setState(() => _tempFilter.clearAll());
                    widget.onClearAll();
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: CustomButton(
                  text: 'Áp dụng',
                  onPressed: () {
                    widget.filter
                      ..selectedDate = _tempFilter.selectedDate
                      ..status = _tempFilter.status
                      ..specialist = _tempFilter.specialist
                      ..service = _tempFilter.service
                      ..room = _tempFilter.room
                      ..customerName = _tempFilter.customerName
                      ..timeRange = _tempFilter.timeRange;
                    widget.onFilterChanged();
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildFilterSection({
    required String title,
    required String value,
    required List<String> options,
    required Function(String) onSelected,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        InkWell(
          onTap: () => _showSelectionDialog(title, options, value, onSelected),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey[300]!),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(value, overflow: TextOverflow.ellipsis),
                ),
                const Icon(Icons.arrow_drop_down, color: Colors.grey),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildTimeRangeFilter() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Khung giờ', style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: TimeRange.defaultRanges.map((timeRange) {
            final isSelected = _tempFilter.timeRange == timeRange;
            return ChoiceChip(
              label: Text(timeRange.label),
              selected: isSelected,
              onSelected: (selected) {
                setState(() {
                  _tempFilter.timeRange = selected ? timeRange : null;
                });
              },
            );
          }).toList(),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  void _showSelectionDialog(
    String title,
    List<String> options,
    String currentValue,
    Function(String) onSelected,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Chọn $title'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: options.length,
            itemBuilder: (context, index) {
              final option = options[index];
              return RadioListTile<String>(
                title: option.startsWith('Tất cả')
                    ? Text(option)
                    : title == 'Trạng thái'
                        ? Text(AppointmentUtils.getStatusText(option))
                        : Text(option),
                value: option,
                groupValue: currentValue,
                onChanged: (value) {
                  if (value != null) {
                    onSelected(value);
                    Navigator.pop(context);
                  }
                },
              );
            },
          ),
        ),
      ),
    );
  }
}

// ========== CUSTOM WIDGETS (giữ nguyên từ file cũ) ==========

class OldStatusBadge extends StatelessWidget {
  final String status;
  const OldStatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final statusText = AppointmentUtils.getStatusText(status);
    final statusColor = AppointmentUtils.getStatusColor(status);
    final statusBackgroundColor =
        AppointmentUtils.getStatusBackgroundColor(status);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: statusBackgroundColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: statusColor, width: 1),
      ),
      child: Text(
        statusText,
        style: TextStyle(
            color: statusColor, fontSize: 10, fontWeight: FontWeight.bold),
      ),
    );
  }
}

class CustomCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? margin;
  final EdgeInsetsGeometry? padding;
  const CustomCard({super.key, required this.child, this.margin, this.padding});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin ?? const EdgeInsets.all(0),
      padding: padding ?? const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 2)),
        ],
      ),
      child: child,
    );
  }
}

class CustomButton extends StatelessWidget {
  final String text;
  final IconData? icon;
  final VoidCallback onPressed;
  final bool isOutlined;
  final double? width;
  final Color? backgroundColor;

  const CustomButton({
    super.key,
    required this.text,
    this.icon,
    required this.onPressed,
    this.isOutlined = false,
    this.width,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width ?? double.infinity,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: isOutlined
              ? Colors.transparent
              : backgroundColor ?? Theme.of(context).primaryColor,
          foregroundColor:
              isOutlined ? Theme.of(context).primaryColor : Colors.white,
          side: isOutlined
              ? BorderSide(color: Theme.of(context).primaryColor)
              : null,
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          elevation: 0,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 20),
              const SizedBox(width: 8),
            ],
            Text(text,
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}

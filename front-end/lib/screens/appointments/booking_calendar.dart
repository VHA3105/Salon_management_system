import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Booking Calendar',
      theme: ThemeData(
        primarySwatch: Colors.deepPurple,
        visualDensity: VisualDensity.adaptivePlatformDensity,
        scaffoldBackgroundColor: const Color(0xFFF0EFFF), // Nền tím nhạt
      ),
      home: const BookingCalendarScreen(),
    );
  }
}

class BookingCalendarScreen extends StatefulWidget {
  const BookingCalendarScreen({super.key});

  @override
  _BookingCalendarScreenState createState() => _BookingCalendarScreenState();
}

class _BookingCalendarScreenState extends State<BookingCalendarScreen> {
  int _selectedDayIndex = 3; // Mặc định chọn Thứ 5 (index 3)

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () {
            // Xử lý khi nhấn nút back
          },
        ),
        title: const Text(
          'Booking Calendar',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 24,
          ),
        ),
        centerTitle: false,
      ),
      body: Column(
        children: [
          Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.deepPurple[100],
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              // Xử lý khi chọn "Calendar View"
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              decoration: BoxDecoration(
                                color: Theme.of(context).primaryColor,
                                borderRadius: BorderRadius.circular(30),
                              ),
                              child: const Center(
                                child: Text(
                                  'Calendar View',
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold),
                                ),
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              // Xử lý khi chọn "Day"
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              child: Center(
                                child: Text(
                                  'Day',
                                  style: TextStyle(
                                      color: Colors.deepPurple[800],
                                      fontWeight: FontWeight.bold),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Bộ lọc (Dropdowns)
          Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Row(
              children: [
                _buildFilterButton('All Specialists'),
                const SizedBox(width: 8),
                _buildFilterButton('All Rooms'),
                const SizedBox(width: 8),
                _buildFilterButton('All Services'),
              ],
            ),
          ),
          // Các ngày trong tuần
          Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(7, (index) {
                final days = ['MO', 'TU', 'WE', 'TH', 'FR', 'SA', 'SU'];
                final dates = [12, 13, 14, 15, 16, 17, 18]; // Ví dụ các ngày
                bool isSelected = index == _selectedDayIndex;
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedDayIndex = index;
                    });
                  },
                  child: Container(
                    width: 45,
                    height: 65,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? Theme.of(context).primaryColor
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(10),
                      border: isSelected
                          ? null
                          : Border.all(color: Colors.grey[300]!),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          days[index],
                          style: TextStyle(
                            color: isSelected ? Colors.white : Colors.black,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${dates[index]}',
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
          const SizedBox(height: 16),
          // Danh sách các cuộc hẹn
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              children: const [
                AppointmentCard(
                    time: '08:00',
                    guest: 'John Doe',
                    service: 'Haircut',
                    room: 'Room B',
                    specialist: null,
                    color: Colors.deepPurple),
                SizedBox(height: 12),
                AppointmentCard(
                    time: '09:00',
                    guest: 'John Doe',
                    service: 'Haircut',
                    room: 'Room B',
                    specialist: null,
                    color: Colors.deepPurple),
                SizedBox(height: 12),
                AppointmentCard(
                    time: '09:00',
                    guest: 'John Doe',
                    service: 'Haircut',
                    room: 'Room B',
                    specialist: 'Ms Sarah',
                    color: Colors.green),
                SizedBox(height: 12),
                AppointmentCard(
                    time: '10:00',
                    guest: 'John Doe',
                    service: 'Haircut',
                    room: 'Room B',
                    specialist: 'Ms Sarah',
                    color: Colors.green),
                SizedBox(height: 12),
                AppointmentCard(
                    time: '02:00',
                    guest: 'John Doe',
                    service: 'Haircut',
                    room: 'Room B',
                    specialist: null,
                    color: Colors.deepPurple),
                SizedBox(height: 12),
              ],
            ),
          ),
        ],
      ),
      // Nút "Create new appointment"
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16.0),
        child: ElevatedButton(
          onPressed: () {
            // Xử lý khi nhấn nút tạo cuộc hẹn mới
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Theme.of(context).primaryColor,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(30),
            ),
            elevation: 5,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min, // Giữ kích thước vừa với nội dung
            children: const [
              Icon(Icons.add, color: Colors.white, size: 28),
              SizedBox(width: 8),
              Text(
                'Create new appointment',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilterButton(String text) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.grey[300]!),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              text,
              style: TextStyle(color: Colors.deepPurple[800], fontSize: 12),
            ),
            const Icon(Icons.keyboard_arrow_down, size: 16, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}

class AppointmentCard extends StatelessWidget {
  final String time;
  final String guest;
  final String service;
  final String room;
  final String? specialist;
  final Color color;

  const AppointmentCard({
    super.key,
    required this.time,
    required this.guest,
    required this.service,
    required this.room,
    this.specialist,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 5,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 4,
            height: 80, // Điều chỉnh chiều cao cho phù hợp
            color: color,
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                time,
                style: const TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Guest: $guest',
                style: const TextStyle(color: Colors.black54, fontSize: 14),
              ),
              Text(
                'Service: $service',
                style: const TextStyle(color: Colors.black54, fontSize: 14),
              ),
              Text(
                'Room: $room',
                style: const TextStyle(color: Colors.black54, fontSize: 14),
              ),
              if (specialist != null)
                Text(
                  'Specialist: $specialist',
                  style: const TextStyle(color: Colors.black54, fontSize: 14),
                ),
            ],
          ),
          const Spacer(),
          // Dấu ba chấm
          const Icon(Icons.more_horiz, color: Colors.grey),
        ],
      ),
    );
  }
}

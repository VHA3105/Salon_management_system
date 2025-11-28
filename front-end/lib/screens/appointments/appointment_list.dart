import 'package:flutter/material.dart';
import '../../utils/app_theme.dart';
import '../../utils/constants.dart';
import '../../widgets/custom_card.dart';
import '../../widgets/common_widgets.dart';
import 'appointment_detail.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'appointment_provider.dart';
import 'appointment_detail.dart';

class AppointmentListScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppointmentProvider>(context);
    final list = provider.appointments;

    return Scaffold(
      appBar: AppBar(title: Text("Appointments")),
      body: ListView.builder(
        itemCount: list.length,
        itemBuilder: (context, index) {
          final a = list[index];

          return ListTile(
            title: Text("Service ID: ${a.serviceId}"),
            subtitle: Text("Customer ID: ${a.customerId}"),
            trailing: Text(a.startTime),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => AppointmentDetailScreen(appointmentId: a.id),
              ),
            ),
          );
        },
      ),
    );
  }
}

import 'package:absensi_with_location/providers/attendance_provider.dart';
import 'package:absensi_with_location/providers/location_provider.dart';
import 'package:absensi_with_location/providers/management_location.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:provider/provider.dart';

class AbsensiPage extends StatefulWidget {
  const AbsensiPage({super.key});

  @override
  State<AbsensiPage> createState() => _AbsensiPageState();
}

class _AbsensiPageState extends State<AbsensiPage> {
  List<String> dataUser = ["Budi Santoso", "Ahmad Yanuar"];
  String userName = "Budi Santoso";

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    context.read<LocationProvider>().getCurrentLocation();
    context.read<ManagementLocationProvider>().fetchLocations();
  }

  @override
  Widget build(BuildContext context) {
    final locationProvider = context.watch<LocationProvider>();
    final locationManager = context.watch<ManagementLocationProvider>();

    final hasUserLocation = locationProvider.currentPosition != null;
    final hasOfficeLocation = locationManager.locations.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Absensi"),
      ),
      body: Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Nama karyawan saat ini berdasarkan data hardcode dengan dua nama
            const Text(
              "Nama Karyawan",
              style: TextStyle(fontSize: 18),
            ),
            DropdownButton<String>(
              value: userName,
              isExpanded: true,
              items: dataUser
                  .map(
                    (String e) => DropdownMenuItem<String>(
                      value: e,
                      child: Text(e),
                    ),
                  )
                  .toList(),
              onChanged: (String? value) {
                setState(() {
                  userName = value!;
                });
              },
            ),

            const SizedBox(height: 20),
            const Text(
              "Status Lokasi",
              style: TextStyle(fontSize: 18),
            ),

            const SizedBox(height: 8),

            /// GPS sedang loading
            if (locationProvider.isLoading)
              const Center(child: CircularProgressIndicator())

            /// Lokasi absensi belum dibuat
            else if (!hasOfficeLocation)
              const Text(
                "Lokasi absensi belum ditentukan",
                style: TextStyle(color: Colors.orange),
              )

            /// GPS belum dapat posisi user
            else if (!hasUserLocation)
              const Text(
                "Mendeteksi lokasi Anda...",
                style: TextStyle(color: Colors.grey),
              )

            /// Siap absensi
            else
              const Text(
                "Lokasi terdeteksi, siap absensi",
                style: TextStyle(color: Colors.green),
              ),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child: MaterialButton(
                color: Colors.blue,
                textColor: Colors.white,
                onPressed: () async {
                  final userPos = locationProvider.currentPosition;
                  final locations = locationManager.locations;

                  if (userPos == null || locations.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("Lokasi belum siap"),
                      ),
                    );
                    return;
                  }

                  final office = locations.first;
                  final distance = Geolocator.distanceBetween(
                    userPos.latitude,
                    userPos.longitude,
                    office.latitude,
                    office.longitude,
                  );

                  if (distance > 50) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("Anda berada di luar radius absensi"),
                        backgroundColor: Colors.red,
                      ),
                    );
                    Navigator.popUntil(context, (route) => route.isFirst);
                    return;
                  }

                  await context.read<AttendanceProvider>().checkIn(
                        name: userName,
                        locationId: office.id!,
                      );

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("Absensi berhasil"),
                      backgroundColor: Colors.green,
                    ),
                  );

                  Navigator.pop(context);
                },
                child: const Text("Absen Sekarang"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:absensi_with_location/data/models/location_models.dart';
import 'package:absensi_with_location/providers/location_provider.dart';
import 'package:absensi_with_location/providers/management_location.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class NewLocation extends StatefulWidget {
  const NewLocation({super.key});

  @override
  State<NewLocation> createState() => _NewLocationState();
}

class _NewLocationState extends State<NewLocation> {
  final TextEditingController _nameController = TextEditingController();
  @override
  Widget build(BuildContext context) {
    final locationProvider = context.watch<LocationProvider>();
    final locationManager = context.watch<ManagementLocationProvider>();
    return Scaffold(
      appBar: AppBar(
        title: const Text("New Location"),
      ),
      body: Container(
        child: Padding(
          padding: EdgeInsets.all(12),
          child: Column(
            children: [
              // INPUT NAMA LOKASI
              const Text(
                "Nama Lokasi",
                style: TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _nameController,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: "Contoh: Kantor Pusat",
                ),
              ),

              const SizedBox(height: 16),

              // BUTTON AMBIL LOKASI
              SizedBox(
                width: double.infinity,
                child: MaterialButton(
                  color: Colors.blue,
                  textColor: Colors.white,
                  onPressed: () {
                    context.read<LocationProvider>().getCurrentLocation();
                  },
                  child: const Text("Ambil Lokasi (Geotagging)"),
                ),
              ),

              const SizedBox(height: 10),

              // STATUS LOKASI
              if (locationProvider.isLoading)
                const Center(child: CircularProgressIndicator()),

              if (locationProvider.currentPosition != null)
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    "Lokasi berhasil diambil\n"
                    "Lat: ${locationProvider.currentPosition!.latitude}\n"
                    "Lng: ${locationProvider.currentPosition!.longitude}",
                    style: const TextStyle(color: Colors.green),
                  ),
                ),

              const Spacer(),

              // BUTTON SIMPAN
              SizedBox(
                width: double.infinity,
                child: MaterialButton(
                  color: Colors.blue,
                  textColor: Colors.white,
                  onPressed: () async {
                    final pos = locationProvider.currentPosition;

                    if (_nameController.text.isEmpty || pos == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Nama dan lokasi wajib diisi"),
                        ),
                      );
                      return;
                    }

                    await locationManager.addLocation(
                      LocationModel(
                        name: _nameController.text,
                        latitude: pos.latitude,
                        longitude: pos.longitude,
                      ),
                    );

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("Lokasi berhasil disimpan"),
                      ),
                    );

                    Navigator.pop(context);
                  },
                  child: const Text("Simpan Lokasi"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

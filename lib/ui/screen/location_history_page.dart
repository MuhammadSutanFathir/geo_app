import 'package:flutter/material.dart';
import 'package:geo_app/ui/widget/location_history_card.dart';
import 'package:geolocator/geolocator.dart';
import 'package:provider/provider.dart';
import 'package:geo_app/provider/location_provider.dart';

class LocationHistoryPage extends StatefulWidget {
  const LocationHistoryPage({super.key});

  @override
  State<LocationHistoryPage> createState() => _LocationHistoryPageState();
}

class _LocationHistoryPageState extends State<LocationHistoryPage> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final permission = await Geolocator.checkPermission();

      if (permission != LocationPermission.always && mounted) {
        await _handleLocationPermission();
      }
    });
  }

  Future<void> _handleLocationPermission() async {
    final permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.always) {
      return;
    }

    if (!mounted) return;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Aktifkan Izin Lokasi'),
        content: const Text(
          'Agar aplikasi dapat mencatat lokasi secara otomatis di latar belakang, '
          'silakan aktifkan izin lokasi dengan langkah berikut:\n\n'
          '1. Buka Pengaturan Aplikasi\n'
          '2. Pilih Izin / Permissions\n'
          '3. Pilih Lokasi\n'
          '4. Pilih "Izinkan setiap saat"',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await Geolocator.openAppSettings();
            },
            child: const Text('Buka Pengaturan'),
          ),
        ],
      ),
    );
  }

  String formatTanggalHaji(DateTime date) {
    const hari = [
      'Senin',
      'Selasa',
      'Rabu',
      'Kamis',
      'Jumat',
      'Sabtu',
      'Minggu',
    ];

    const bulan = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];

    return '${hari[date.weekday - 1]}, '
        '${date.day} '
        '${bulan[date.month - 1]} '
        '${date.year}';
  }

  String formatJamHaji(DateTime date) {
    return 'Pukul '
        '${date.hour.toString().padLeft(2, '0')}:'
        '${date.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Lokasi Jamaah'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
            onPressed: () async {
              final provider = context.read<LocationProvider>();
              await provider.loadAllLocations();
            },
          ),
        ],
      ),

      floatingActionButton: Consumer<LocationProvider>(
        builder: (context, provider, _) {
          final isLoading = provider.isLoading;

          return FloatingActionButton.extended(
            backgroundColor: isLoading ? Colors.grey.shade400 : Colors.blue,
            icon: isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.my_location),

            label: Text(
              isLoading ? 'Menyimpan...' : 'Simpan Lokasi',
              style: const TextStyle(color: Colors.white),
            ),

            onPressed: isLoading
                ? null
                : () async {
                    final permission = await Geolocator.checkPermission();
                    if (permission != LocationPermission.always) {
                      await _handleLocationPermission();
                      return;
                    }

                    await provider.saveLocationForeground();
                    await provider.loadAllLocations();
                  },
          );
        },
      ),

      body: Consumer<LocationProvider>(
        builder: (context, provider, _) {
          final locations = provider.locationList;

          if (locations == null) {
            return const Center(child: CircularProgressIndicator());
          }

          if (locations.isEmpty) {
            return const Center(
              child: Text(
                'Belum ada riwayat lokasi',
                style: TextStyle(fontSize: 16),
              ),
            );
          }

          return ListView.builder(
            itemCount: locations.length,
            itemBuilder: (context, index) {
              return LocationHistoryCard(item: locations[index]);
            },
          );
        },
      ),
    );
  }
}

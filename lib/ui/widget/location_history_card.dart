import 'package:flutter/material.dart';
import 'package:geo_app/data/model/location_history.dart';

class LocationHistoryCard extends StatelessWidget {
  final LocationHistory item;

  const LocationHistoryCard({super.key, required this.item});

  String _formatTanggal(DateTime date) {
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

  String _formatJam(DateTime date) {
    return 'Pukul '
        '${date.hour.toString().padLeft(2, '0')}:'
        '${date.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final date = DateTime.tryParse(item.date);

    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: const Icon(Icons.location_on, color: Colors.red, size: 32),
        title: Text(
          date != null ? _formatTanggal(date) : item.date,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            if (date != null)
              Text(_formatJam(date), style: const TextStyle(fontSize: 14)),
            const SizedBox(height: 6),
            Text(item.address, style: const TextStyle(fontSize: 14)),
            const SizedBox(height: 4),
            Text(
              'Koordinat: ${item.latitude}, ${item.longitude}',
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import '../../models/ride.dart';
import '../../services/ride_service.dart';

class RideHistoryScreen extends StatefulWidget {
  const RideHistoryScreen({super.key});

  @override
  State<RideHistoryScreen> createState() => _RideHistoryScreenState();
}

class _RideHistoryScreenState extends State<RideHistoryScreen> {
  List<Ride> _rides = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
    });
    try {
      final list = await RideService.instance.fetchHistory();
      setState(() {
        _rides = list;
      });
    } catch (_) {} finally {
      setState(() {
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat perjalanan'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _rides.isEmpty
              ? const Center(child: Text('Belum ada riwayat perjalanan.'))
              : ListView.separated(
                  itemCount: _rides.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final r = _rides[index];
                    return ListTile(
                      title: Text('\${r.pickupAddress} → \${r.destAddress}'),
                      subtitle: Text(
                        '\${r.status.label} • Rp \${r.price}',
                      ),
                    );
                  },
                ),
    );
  }
}

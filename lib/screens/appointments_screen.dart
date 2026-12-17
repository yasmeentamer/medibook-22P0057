import 'package:flutter/material.dart';

import '../contract/keys.dart';
import '../contract/service_scope.dart';
import '../models/appointment.dart';
import '../theme.dart';


class AppointmentsScreen extends StatefulWidget {
  const AppointmentsScreen({super.key});

  @override
  State<AppointmentsScreen> createState() => _AppointmentsScreenState();
}

class _AppointmentsScreenState extends State<AppointmentsScreen> {
  List<Appointment> _items = const [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      
      final items = await ServiceScope.of(context).store.getAll();
      if (!mounted) return;
      setState(() {
        _items = items;
        _loading = false;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Could not load bookings: $e';
        _loading = false;
      });
    }
  }

  Future<void> _askDelete(Appointment appointment) async {
    final store = ServiceScope.of(context).store;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete booking?'),
        content: const Text('This booking will be removed.'),
        actions: [
          TextButton(
            key: K.cancelDelete,
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            key: K.confirmDelete,
            style: TextButton.styleFrom(foregroundColor: kError),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || appointment.id == null) return;
    await store.delete(appointment.id!);
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My appointments')),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator(color: kTeal));
    }
    if (_error != null) {
      return Center(child: Text(_error!, style: kErrorStyle));
    }
    if (_items.isEmpty) {
      return const Center(
        child: Text('No bookings yet.',
            key: K.emptyAppointments, style: kSecondaryStyle),
      );
    }
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Total: ${_items.length}', style: kSecondaryStyle),
          const SizedBox(height: 8),
          for (final a in _items) _buildCard(a),
        ],
      ),
    );
  }

  Widget _buildCard(Appointment a) {
    final id = a.id ?? -1;
    return Card(
      key: K.appointmentCard(id),
      color: Colors.white,
      surfaceTintColor: Colors.transparent,
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(borderRadius: kRadius),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 4, 12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(a.patientName, style: kNameStyle),
                  const SizedBox(height: 2),
                  Text(a.doctorName, style: kSecondaryStyle),
                  Text('${a.date} · ${a.time}', style: kSecondaryStyle),
                ],
              ),
            ),
            IconButton(
              key: K.appointmentDelete(id),
              tooltip: 'Delete',
              color: kError,
              icon: const Icon(Icons.delete_outline),
              onPressed: () => _askDelete(a),
            ),
          ],
        ),
      ),
    );
  }
}
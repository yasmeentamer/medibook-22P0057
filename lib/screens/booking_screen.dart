import 'package:flutter/material.dart';

import '../contract/keys.dart';
import '../contract/service_scope.dart';
import '../models/appointment.dart';
import '../theme.dart';
import '../utils/validators.dart';
import '../variant.dart';
import 'appointments_screen.dart';

class BookingScreen extends StatefulWidget {
  const BookingScreen({
    super.key,
    required this.doctorId,
    required this.doctorName,
    required this.city,
  });

  final int doctorId;
  final String doctorName;
  final String city;

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _dateController = TextEditingController();
  final _timeController = TextEditingController();
  bool _submitted = false;
  bool _saving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _dateController.dispose();
    _timeController.dispose();
    super.dispose();
  }

  String _two(int n) => n.toString().padLeft(2, '0');

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: today,
      firstDate: today,
      lastDate: DateTime(now.year + 2, 12, 31),
    );
    if (picked == null) return;
    _dateController.text =
        '${picked.year}-${_two(picked.month)}-${_two(picked.day)}';
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked == null) return;
    _timeController.text = '${_two(picked.hour)}:${_two(picked.minute)}';
  }

  Future<void> _confirm() async {
    setState(() => _submitted = true);
    if (!_formKey.currentState!.validate()) return;

    final services = ServiceScope.of(context);
    final appointment = Appointment(
      doctorId: widget.doctorId,
      doctorName: widget.doctorName,
      patientName: _nameController.text.trim(),
      phone: _phoneController.text.trim(),
      date: _dateController.text,
      time: _timeController.text,
      userEmail: services.auth.currentEmail ?? '',
    );

    setState(() => _saving = true);
    try {
      await services.store.insert(appointment);
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not save the booking: $e')));
      return;
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Booking saved')));

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const AppointmentsScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Book')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          autovalidateMode: _submitted
              ? AutovalidateMode.always
              : AutovalidateMode.disabled,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                key: K.bookingDoctorCard,
                color: kTint,
                surfaceTintColor: Colors.transparent,
                margin: EdgeInsets.zero,
                shape: RoundedRectangleBorder(
                  borderRadius: kRadius,
                  side: const BorderSide(color: kTeal),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(widget.doctorName, style: kNameStyle),
                      const SizedBox(height: 4),
                      Text(widget.city, style: kSecondaryStyle),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                key: K.patientName,
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Patient name *'),
                validator: validatePatientName,
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: K.phone,
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Phone *',
                  hintText: '11 digits, starts with $phonePrefix',
                ),
                validator: validatePhone,
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: K.date,
                controller: _dateController,
                readOnly: true,
                onTap: _pickDate,
                decoration: const InputDecoration(
                  labelText: 'Date *',
                  hintText: 'yyyy-MM-dd',
                  suffixIcon: Icon(Icons.calendar_today),
                ),
                validator: validateDate,
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: K.time,
                controller: _timeController,
                readOnly: true,
                onTap: _pickTime,
                decoration: const InputDecoration(
                  labelText: 'Time *',
                  hintText: 'HH:mm',
                  suffixIcon: Icon(Icons.access_time),
                ),
                validator: validateTime,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                key: K.confirm,
                onPressed: _saving ? null : _confirm,
                child: const Text('Confirm booking'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

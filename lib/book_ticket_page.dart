import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class BookTicketPage extends StatefulWidget {
  const BookTicketPage({super.key});

  @override
  State<BookTicketPage> createState() => _BookTicketPageState();
}

class _BookTicketPageState extends State<BookTicketPage> {
  final formKey = GlobalKey<FormState>();

  final passengerController = TextEditingController();
  final fromController = TextEditingController();
  final toController = TextEditingController();
  final seatController = TextEditingController();

  DateTime? selectedDate;
  bool isLoading = false;

  // REGEX VALIDATORS

  // Name: only letters and spaces, min 2 characters
  String? validateName(String? value) {
    if (value == null || value.isEmpty) return 'Passenger name is required';

    final nameRegex = RegExp(r'^[a-zA-Z\s]{2,}$');
    if (!nameRegex.hasMatch(value.trim())) {
      return 'Name must have only letters (min 2 characters)';
    }
    return null;
  }

  // Station: letters, numbers, spaces allowed — min 2 chars
  String? validateStation(String? value, String fieldName) {
    if (value == null || value.isEmpty) return '$fieldName is required';

    final stationRegex = RegExp(r'^[a-zA-Z0-9\s]{2,}$');
    if (!stationRegex.hasMatch(value.trim())) {
      return '$fieldName must have at least 2 characters';
    }
    return null;
  }

  // Seat number: optional, but if filled must be like A1, B12, 5A etc.
  String? validateSeat(String? value) {
    if (value == null || value.isEmpty) return null; // optional field

    final seatRegex = RegExp(r'^[A-Za-z0-9]{1,5}$');
    if (!seatRegex.hasMatch(value.trim())) {
      return 'Seat must be alphanumeric (e.g. A1, B12)';
    }
    return null;
  }

  // Check date is selected
  String? validateDate() {
    if (selectedDate == null) return 'Please select a travel date';
    return null;
  }

  // DATE PICKER 

  Future<void> pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(), // can't pick past dates
      lastDate: DateTime(2027),
    );
    if (picked != null) {
      setState(() => selectedDate = picked);
    }
  }

  //  CREATE: Save ticket to Supabase

  Future<void> bookTicket() async {
    // Validate all form fields first
    if (!formKey.currentState!.validate()) return;

    // Check date separately since it's not a TextFormField
    if (selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a travel date'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      // Get the current logged-in user's ID
      final userId = Supabase.instance.client.auth.currentUser!.id;

      // Insert new ticket into the Supabase 'tickets' table
      await Supabase.instance.client.from('tickets').insert({
        'user_id': userId,
        'passenger_name': passengerController.text.trim(),
        'from_station': fromController.text.trim(),
        'to_station': toController.text.trim(),
        'travel_date': selectedDate!.toIso8601String().split('T')[0], // YYYY-MM-DD
        'seat_number': seatController.text.trim(),
        'status': 'confirmed',
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Ticket booked successfully! 🎉'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context); // Go back to home page
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error booking ticket: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }

    setState(() => isLoading = false);
  }

  //  UI

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text('Book a Ticket'),
        backgroundColor: const Color(0xFF1565C0),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Passenger Details',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1565C0),
                ),
              ),
              const SizedBox(height: 16),

              // Passenger name with name regex
              TextFormField(
                controller: passengerController,
                validator: validateName,
                decoration: const InputDecoration(
                  labelText: 'Passenger Name *',
                  prefixIcon: Icon(Icons.person_outline),
                  border: OutlineInputBorder(),
                  filled: true,
                  fillColor: Colors.white,
                ),
              ),
              const SizedBox(height: 16),

              // From station with station regex
              TextFormField(
                controller: fromController,
                validator: (value) => validateStation(value, 'From Station'),
                decoration: const InputDecoration(
                  labelText: 'From Station *',
                  prefixIcon: Icon(Icons.location_on_outlined),
                  border: OutlineInputBorder(),
                  filled: true,
                  fillColor: Colors.white,
                ),
              ),
              const SizedBox(height: 16),

              // To station with station regex
              TextFormField(
                controller: toController,
                validator: (value) => validateStation(value, 'To Station'),
                decoration: const InputDecoration(
                  labelText: 'To Station *',
                  prefixIcon: Icon(Icons.location_on),
                  border: OutlineInputBorder(),
                  filled: true,
                  fillColor: Colors.white,
                ),
              ),
              const SizedBox(height: 16),

              // Seat number (optional) with seat regex
              TextFormField(
                controller: seatController,
                validator: validateSeat,
                decoration: const InputDecoration(
                  labelText: 'Seat Number (optional, e.g. A1)',
                  prefixIcon: Icon(Icons.event_seat_outlined),
                  border: OutlineInputBorder(),
                  filled: true,
                  fillColor: Colors.white,
                ),
              ),
              const SizedBox(height: 16),

              // Date picker button
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: pickDate,
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    side: const BorderSide(color: Color(0xFF1565C0)),
                  ),
                  icon: const Icon(Icons.calendar_today,
                      color: Color(0xFF1565C0)),
                  label: Text(
                    selectedDate == null
                        ? 'Select Travel Date *'
                        : 'Travel Date: ${selectedDate!.toLocal().toString().split(' ')[0]}',
                    style: const TextStyle(color: Color(0xFF1565C0)),
                  ),
                ),
              ),
              const SizedBox(height: 28),

              // Book button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: isLoading ? null : bookTicket,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1565C0),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  icon: const Icon(Icons.confirmation_number_outlined),
                  label: isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text('Book Ticket',
                          style: TextStyle(fontSize: 16)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
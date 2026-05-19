import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class EditTicketPage extends StatefulWidget {
  final Map<String, dynamic> ticket; // Ticket data passed from home page

  const EditTicketPage({super.key, required this.ticket});

  @override
  State<EditTicketPage> createState() => _EditTicketPageState();
}

class _EditTicketPageState extends State<EditTicketPage> {
  final formKey = GlobalKey<FormState>();

  late TextEditingController passengerController;
  late TextEditingController fromController;
  late TextEditingController toController;
  late TextEditingController seatController;

  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    // Pre-fill fields with existing ticket data
    passengerController =
        TextEditingController(text: widget.ticket['passenger_name']);
    fromController =
        TextEditingController(text: widget.ticket['from_station']);
    toController =
        TextEditingController(text: widget.ticket['to_station']);
    seatController =
        TextEditingController(text: widget.ticket['seat_number'] ?? '');
  }

  //REGEX VALIDATORS

  String? validateName(String? value) {
    if (value == null || value.isEmpty) return 'Passenger name is required';
    final nameRegex = RegExp(r'^[a-zA-Z\s]{2,}$');
    if (!nameRegex.hasMatch(value.trim())) {
      return 'Name must have only letters (min 2 characters)';
    }
    return null;
  }

  String? validateStation(String? value, String fieldName) {
    if (value == null || value.isEmpty) return '$fieldName is required';
    final stationRegex = RegExp(r'^[a-zA-Z0-9\s]{2,}$');
    if (!stationRegex.hasMatch(value.trim())) {
      return '$fieldName must have at least 2 characters';
    }
    return null;
  }

  String? validateSeat(String? value) {
    if (value == null || value.isEmpty) return null; // optional
    final seatRegex = RegExp(r'^[A-Za-z0-9]{1,5}$');
    if (!seatRegex.hasMatch(value.trim())) {
      return 'Seat must be alphanumeric (e.g. A1, B12)';
    }
    return null;
  }

  //UPDATE: Save changes to Supabase 

  Future<void> updateTicket() async {
    if (!formKey.currentState!.validate()) return;

    setState(() => isLoading = true);

    try {
      // Update only this ticket using its unique ID
      await Supabase.instance.client
          .from('tickets')
          .update({
            'passenger_name': passengerController.text.trim(),
            'from_station': fromController.text.trim(),
            'to_station': toController.text.trim(),
            'seat_number': seatController.text.trim(),
          })
          .eq('id', widget.ticket['id']); // match by ticket id

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Ticket updated successfully!'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context); // Go back to home
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error updating ticket: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }

    setState(() => isLoading = false);
  }

  // DELETE: Remove ticket from Supabase 

  Future<void> deleteTicket() async {
    // Show confirmation dialog
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Cancel Ticket?'),
        content:
            const Text('Are you sure you want to cancel this ticket? This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('No'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Yes, Cancel',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirm != true) return; // User pressed No

    setState(() => isLoading = true);

    try {
      // Delete ticket from Supabase where id matches
      await Supabase.instance.client
          .from('tickets')
          .delete()
          .eq('id', widget.ticket['id']);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Ticket cancelled!'),
            backgroundColor: Colors.red,
          ),
        );
        Navigator.pop(context); // Go back to home
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }

    setState(() => isLoading = false);
  }

  // UI 

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text('Edit Ticket'),
        backgroundColor: const Color(0xFF1565C0),
        foregroundColor: Colors.white,
        actions: [
          // Delete button in top right corner
          IconButton(
            icon: const Icon(Icons.delete, color: Colors.red),
            tooltip: 'Cancel Ticket',
            onPressed: isLoading ? null : deleteTicket,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Edit Ticket Details',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1565C0),
                ),
              ),
              const SizedBox(height: 16),

              // Passenger name with regex
              TextFormField(
                controller: passengerController,
                validator: validateName,
                decoration: const InputDecoration(
                  labelText: 'Passenger Name',
                  prefixIcon: Icon(Icons.person_outline),
                  border: OutlineInputBorder(),
                  filled: true,
                  fillColor: Colors.white,
                ),
              ),
              const SizedBox(height: 16),

              // From station with regex
              TextFormField(
                controller: fromController,
                validator: (value) => validateStation(value, 'From Station'),
                decoration: const InputDecoration(
                  labelText: 'From Station',
                  prefixIcon: Icon(Icons.location_on_outlined),
                  border: OutlineInputBorder(),
                  filled: true,
                  fillColor: Colors.white,
                ),
              ),
              const SizedBox(height: 16),

              // To station with regex
              TextFormField(
                controller: toController,
                validator: (value) => validateStation(value, 'To Station'),
                decoration: const InputDecoration(
                  labelText: 'To Station',
                  prefixIcon: Icon(Icons.location_on),
                  border: OutlineInputBorder(),
                  filled: true,
                  fillColor: Colors.white,
                ),
              ),
              const SizedBox(height: 16),

              // Seat number with regex
              TextFormField(
                controller: seatController,
                validator: validateSeat,
                decoration: const InputDecoration(
                  labelText: 'Seat Number (optional)',
                  prefixIcon: Icon(Icons.event_seat_outlined),
                  border: OutlineInputBorder(),
                  filled: true,
                  fillColor: Colors.white,
                ),
              ),
              const SizedBox(height: 28),

              // Save changes button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: isLoading ? null : updateTicket,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1565C0),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  icon: const Icon(Icons.save_outlined),
                  label: isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text('Save Changes',
                          style: TextStyle(fontSize: 16)),
                ),
              ),
              const SizedBox(height: 12),

              // Cancel ticket button (alternative to top-right delete icon)
              SizedBox(
                width: double.infinity,
                height: 50,
                child: OutlinedButton.icon(
                  onPressed: isLoading ? null : deleteTicket,
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.red),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  icon: const Icon(Icons.cancel_outlined, color: Colors.red),
                  label: const Text(
                    'Cancel This Ticket',
                    style: TextStyle(color: Colors.red, fontSize: 16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
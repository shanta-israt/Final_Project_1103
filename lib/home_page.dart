import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'book_ticket_page.dart';
import 'edit_ticket_page.dart';
import 'login_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // This list stores all tickets fetched from Supabase
  List<Map<String, dynamic>> tickets = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadTickets(); // Automatically load tickets when page opens
  }

  // READ: Fetch all tickets for the logged-in user 

  Future<void> loadTickets() async {
    setState(() => isLoading = true);

    // Fetch tickets from Supabase — RLS ensures only this user's tickets come back
    final response = await Supabase.instance.client
        .from('tickets')
        .select()
        .order('created_at', ascending: false); // newest first

    setState(() {
      tickets = List<Map<String, dynamic>>.from(response);
      isLoading = false;
    });
  }

  // DELETE: Remove a ticket directly from the home list

  Future<void> deleteTicket(String ticketId) async {
    // Ask user to confirm before deleting
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Cancel Ticket?'),
        content: const Text('Are you sure you want to cancel this ticket?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('No'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Yes, Cancel', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm != true) return; // User pressed No — do nothing

    // Delete the ticket from Supabase where id matches
    await Supabase.instance.client
        .from('tickets')
        .delete()
        .eq('id', ticketId);

    // Show confirmation and refresh the list
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ticket cancelled successfully'),
          backgroundColor: Colors.red,
        ),
      );
      loadTickets(); // Reload the list
    }
  }

  //LOGOUT 

  Future<void> logout() async {
    await Supabase.instance.client.auth.signOut();
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginPage()),
      );
    }
  }

  // HELPER: Color based on ticket status 

  Color statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'confirmed':
        return Colors.green;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.orange;
    }
  }

  //UI 

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text('My Tickets'),
        backgroundColor: const Color(0xFF1565C0),
        foregroundColor: Colors.white,
        actions: [
          // Logout button
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: logout,
          ),
        ],
      ),

      // Floating button to book a new ticket
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFF1565C0),
        foregroundColor: Colors.white,
        onPressed: () async {
          // Go to Book Ticket page, then refresh when coming back
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const BookTicketPage()),
          );
          loadTickets();
        },
        icon: const Icon(Icons.add),
        label: const Text('Book Ticket'),
      ),

      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : tickets.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.train, size: 64, color: Colors.grey),
                      SizedBox(height: 12),
                      Text(
                        'No tickets yet!\nTap + to book one.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey, fontSize: 16),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  // Pull down to refresh the list
                  onRefresh: loadTickets,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: tickets.length,
                    itemBuilder: (context, index) {
                      final ticket = tickets[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(16),
                          leading: const CircleAvatar(
                            backgroundColor: Color(0xFF1565C0),
                            child: Icon(Icons.train, color: Colors.white),
                          ),
                          title: Text(
                            ticket['passenger_name'],
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 4),
                              // From → To
                              Text(
                                '${ticket['from_station']}  →  ${ticket['to_station']}',
                                style: const TextStyle(fontSize: 13),
                              ),
                              Text('Date: ${ticket['travel_date']}'),
                              if (ticket['seat_number'] != null &&
                                  ticket['seat_number'].toString().isNotEmpty)
                                Text('Seat: ${ticket['seat_number']}'),
                              const SizedBox(height: 4),
                              // Status badge
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: statusColor(ticket['status']).withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                      color: statusColor(ticket['status'])),
                                ),
                                child: Text(
                                  ticket['status'].toUpperCase(),
                                  style: TextStyle(
                                    color: statusColor(ticket['status']),
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          // Delete button on the right
                          trailing: Column(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              // Edit button
                              GestureDetector(
                                onTap: () async {
                                  await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          EditTicketPage(ticket: ticket),
                                    ),
                                  );
                                  loadTickets();
                                },
                                child: const Icon(Icons.edit,
                                    color: Color(0xFF1565C0)),
                              ),
                              // Delete button
                              GestureDetector(
                                onTap: () => deleteTicket(ticket['id']),
                                child: const Icon(Icons.delete,
                                    color: Colors.red),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart'; 
import '../../core/app_theme.dart';
import '../../data/event_model.dart';
import '../widgets/primary_button.dart';

// Enum to manage the state of the mock booking process
enum BookingState { initial, loading, success, failure }


class DetailsScreen extends StatefulWidget {
  final EventModel event;
  final Set<String> likedEvents; 
  final Function(String eventUniqueKey) toggleLike; 
  final String uniqueKey; 

  const DetailsScreen({
    super.key, 
    required this.event, 
    required this.likedEvents,
    required this.toggleLike,
    required this.uniqueKey,
  });

  @override
  State<DetailsScreen> createState() => _DetailsScreenState();
}

class _DetailsScreenState extends State<DetailsScreen> {
  late final String _eventUniqueKey = widget.uniqueKey; 
  BookingState _bookingState = BookingState.initial;
  
  void _handleLikeToggle() {
    widget.toggleLike(_eventUniqueKey);
    
    setState(() {}); 
  }
  
  void _shareEvent() {
    final String shareText = 
      "Check out this amazing event on Tixoo!\n\n"
      "🎟️ ${widget.event.title}\n"
      "📍 Location: ${widget.event.location}\n"
      "📅 Date & Time: ${widget.event.date}, ${widget.event.time}\n"
      "💰 Ticket Price: ${widget.event.price.replaceAll(" Onwards", "")}";

    Share.share(shareText, subject: widget.event.title);
  }
  
  //  Mock API Booking Handler
  void _handleBooking() async {
    setState(() {
      _bookingState = BookingState.loading;
    });

    
    final success = await MockBookingService.processBooking(widget.event.title);

    setState(() {
      _bookingState = success ? BookingState.success : BookingState.failure;
    });
    
   
    Future.delayed(const Duration(seconds: 3), () {
      if (_bookingState != BookingState.initial) {
        setState(() {
          _bookingState = BookingState.initial;
        });
      }
    });
  }

  // --- Image Handling Widget ---
  Widget _buildImage(String path) {
    bool isNetwork = path.startsWith('http') || path.startsWith('https');
    
    
    ImageProvider imageProvider = isNetwork 
        ? NetworkImage(path) 
        : AssetImage(path) as ImageProvider;

    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: Image(
        image: imageProvider,
        height: 450,
        width: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (c, e, s) => Container(
          height: 450,
          color: Colors.grey[300],
          child: const Icon(Icons.error_outline, size: 50, color: Colors.grey),
        ),
      ),
    );
  }
  
  
  Widget _buildBookingFooter() {
    String buttonText = "Book Now";
    Color buttonColor = AppTheme.primaryColor;
    
    if (_bookingState == BookingState.loading) {
      buttonText = "Processing...";
      buttonColor = AppTheme.primaryColor.withValues(alpha: 0.6);
    } else if (_bookingState == BookingState.success) {
      buttonText = "Booked! 🎉";
      buttonColor = Colors.lightGreen.shade700;
    } else if (_bookingState == BookingState.failure) {
      buttonText = "Try Again";
      buttonColor = Colors.red.shade700;
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey.shade200)),
      ),
      child: SafeArea(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("Base Price", style: TextStyle(color: Colors.grey, fontSize: 12)),
                Text(
                  widget.event.price.replaceAll(" Onwards", ""),
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black)
                ),
              ],
            ),
            SizedBox(
              width: 160,
              child: ElevatedButton(
                onPressed: _bookingState == BookingState.loading ? null : _handleBooking,
                style: ElevatedButton.styleFrom(
                  backgroundColor: buttonColor,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                  textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                ),
                child: _bookingState == BookingState.loading
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                  : Text(buttonText),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isLiked = widget.likedEvents.contains(_eventUniqueKey);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: Icon(
              isLiked ? Icons.favorite : Icons.favorite_border,
              color: isLiked ? AppTheme.primaryColor : Colors.black,
            ),
            onPressed: _handleLikeToggle, 
          ),
          IconButton(
            icon: const Icon(Icons.share_outlined, color: Colors.black),
            onPressed: _shareEvent, 
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Main Event Image 
                  _buildImage(widget.event.imageUrl),
                  
                  const SizedBox(height: 24),

                  // Title
                  Text(
                    widget.event.title, 
                    style: Theme.of(context).textTheme.displayLarge?.copyWith(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      height: 1.2
                    ),
                  ),

                  const SizedBox(height: 24),
                  const Divider(color: Color(0xFFEEEEEE), thickness: 1),
                  const SizedBox(height: 24),

                  //  Date and Time Row
                  _buildDetailRow(
                    context,
                    icon: Icons.calendar_month_outlined,
                    label: "Date and Time",
                    value: "${widget.event.date}, ${widget.event.time}",
                  ),

                  const SizedBox(height: 20),

                  //  Location Row
                  _buildDetailRow(
                    context,
                    icon: Icons.location_on_outlined,
                    label: "Location",
                    value: widget.event.location,
                  ),
                  
                  const SizedBox(height: 40), 
                  
                 
                  if (_bookingState != BookingState.initial)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 20),
                      child: _buildStatusMessage(),
                    ),
                ],
              ),
            ),
          ),

          // Bottom Action Bar (Price + Button)
          _buildBookingFooter(),
        ],
      ),
    );
  }
  
  Widget _buildStatusMessage() {
    IconData icon;
    String message;
    Color color;

    switch (_bookingState) {
      case BookingState.loading:
        icon = Icons.hourglass_empty;
        message = "Securing your spot, please wait...";
        color = Colors.orange;
        break;
      case BookingState.success:
        icon = Icons.check_circle;
        message = "Success! Tickets confirmed and sent to your email.";
        color = AppTheme.primaryColor;
        break;
      case BookingState.failure:
        icon = Icons.error;
        message = "Payment failed or seats sold out. Please try again.";
        color = Colors.red;
        break;
      case BookingState.initial:
        return const SizedBox.shrink(); 
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color),
      ),
      child: Row(
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: TextStyle(color: color, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }

  
  Widget _buildDetailRow(BuildContext context, {required IconData icon, required String label, required String value, String? value2}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFEEEEEE), 
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: Colors.grey[600]),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
              const SizedBox(height: 4),
              Text(
                value, 
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Colors.black)
              ),
              if (value2 != null) Text(
                value2, 
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Colors.black)
              ),
            ],
          ),
        ),
        const Icon(Icons.arrow_outward, size: 20, color: AppTheme.primaryColor) // Green Arrow
      ],
    );
  }
}
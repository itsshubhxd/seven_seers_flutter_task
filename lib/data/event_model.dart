class EventModel {
  final String title;
  final String description;
  final String date;
  final String time;
  final String location;
  final String price;
  final String imageUrl;
  final String category;
  final bool isFavorite;

  EventModel({
    required this.title,
    required this.description,
    required this.date,
    required this.time,
    required this.location,
    required this.price,
    required this.imageUrl,
    required this.category,
    this.isFavorite = false,
  });
}

// --- MOCK DATA (For Search and Trending Uniformity) ---

final List<EventModel> mockEvents = [
  //  Nelangsa Randung 
  EventModel(
    title: "Nelangsa Randung in Delhi 2025",
    description: "Experience the magic of live music with Nelangsa Randung in a spectacular evening.",
    date: "Sunday 21 August",
    time: "10:30PM onwards",
    location: "Phoenix Palassio, Lucknow",
    price: "₹ 1,999 Onwards",
    
    imageUrl: "assets/images/trending_1.jpg", 
    category: "Music",
  ),
  
  //  Sartinder Sartaaj 
  EventModel(
    title: "Sartinder Sartaaj Live in Lucknow",
    description: "The soulful voice of Punjab is coming to your city. Don't miss this mesmerizing performance.",
    date: "Sun, 25 Jan",
    time: "7:30 PM",
    location: "Ekana International Stadium, Lucknow",
    price: "₹ 1499 Onwards",
    
    imageUrl: "assets/images/trending_2.jpg",
    category: "Music",
    isFavorite: true,
  ),
  
  //  Casa Bacardi (Now uses trending local asset 3 for visibility consistency)
  EventModel(
    title: "Casa Bacardi on Tour | Lucknow ft. Aditya Rikhari",
    description: "Baaki nahi ab koi sharam... join the biggest party in town with Aditya Rikhari.",
    date: "Sun, 21 Sept",
    time: "5:00 PM",
    location: "Phoenix Palassio, Lucknow",
    price: "₹ 699",
    
    imageUrl: "assets/images/trending_3.jpg",
    category: "Club",
  ),
  
  // Extra Event for Scrolling 
  EventModel(
    title: "Comedy Special: Standup Live",
    description: "Laugh out loud with the best comics in India.",
    date: "Sat, 20 Sept",
    time: "8:00 PM",
    location: "Indira Gandhi Pratishthan",
    price: "₹ 499",
    imageUrl: "assets/images/trending_2.jpg", 
    category: "Stand-up",
  ),
];

// --- MOCK API CALL SIMULATION ---
class MockBookingService {
  static Future<bool> processBooking(String eventTitle) async {
    await Future.delayed(const Duration(seconds: 2));
    final success = (eventTitle.length % 4 != 0); 
    return success;
  }
}
import 'dart:async';
import 'dart:ui'; // Required for ImageFilter
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart'; // For your SVG icons
import '../../core/app_theme.dart';
import '../../data/event_model.dart';
import 'details_screen.dart'; // Import the Details Screen

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // --- STATE VARIABLES ---
  
  // Search
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = "";
  final List<EventModel> _searchResults = [];

  // Logic - Central source of truth for liked items (Marked final for type consistency)
  final Set<String> _likedEvents = {}; 
  final Set<String> _likedArtists = {};
  int _selectedCategoryIndex = 0; 
  String _selectedFilter = "Filters"; 

  // Sliders
  late PageController _trendingController;
  final PageController _offersController = PageController();
  final PageController _promotersController = PageController();
  
  // Infinite Scroll State
  Timer? _offersTimer;
  Timer? _promotersTimer;

  final List<String> _offerImages = [
    "assets/images/trending_1.jpg", 
    "assets/images/trending_2.jpg",
  ];

  final List<String> _filters = ["Filters", "Today", "Tomorrow", "Weekend", "Free", "Music"];
  
  // New: Defined Full Event Models for the "All Events" list
  final List<EventModel> _satinderEvents = List.generate(5, (index) {
    // Corrected Price logic based on previous request
    String price = (index == 0 || index == 4) ? "₹ 1499" : "₹ 1499 Onwards";
    return EventModel(
      // Corrected case for display
      title: "Sartinder Sartaaj Live in Lucknow",
      description: "The soulful voice of Punjab is coming to your city. Don't miss this mesmerizing performance.",
      date: "Sun, 25 Jan",
      time: "7:30 PM",
      location: "Ekana International Stadium, Lucknow",
      price: price,
      // CRITICAL FIX: Corrected asset path case to uppercase 'S'
      imageUrl: "assets/images/Sartinder_event-${index + 1}.jpg", 
      category: "Music",
      isFavorite: false,
    );
  });
  
  // Custom Events List for Trending section (using updated local assets from event_model.dart)
  final List<EventModel> _trendingEvents = mockEvents;

  @override
  void initState() {
    super.initState();
    // Start at page 500 for infinite scrolling illusion
    _trendingController = PageController(initialPage: 500, viewportFraction: 0.60);
    _startAutoSliders();
    
    _searchController.addListener(() {
      _onSearchChanged(_searchController.text);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _trendingController.dispose();
    _offersController.dispose();
    _promotersController.dispose();
    _offersTimer?.cancel();
    _promotersTimer?.cancel();
    super.dispose();
  }

  void _startAutoSliders() {
    _offersTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
      if (_offersController.hasClients) {
        int nextPage = (_offersController.page?.round() ?? 0) + 1;
        if (nextPage >= _offerImages.length) nextPage = 0;
        _offersController.animateToPage(nextPage, duration: const Duration(milliseconds: 600), curve: Curves.easeInOut);
      }
    });

    _promotersTimer = Timer.periodic(const Duration(seconds: 4), (timer) {
      if (_promotersController.hasClients) {
        int nextPage = (_promotersController.page?.round() ?? 0) + 1;
        if (nextPage >= 2) nextPage = 0; 
        _promotersController.animateToPage(nextPage, duration: const Duration(milliseconds: 600), curve: Curves.easeInOut);
      }
    });
  }

  // --- LOGIC METHODS ---

  void _toggleEventHeart(String eventUniqueKey) {
    setState(() {
      if (_likedEvents.contains(eventUniqueKey)) {
        _likedEvents.remove(eventUniqueKey);
      } else {
        _likedEvents.add(eventUniqueKey);
      }
    });
  }

  void _toggleArtistHeart(String artistName) {
    setState(() {
      if (_likedArtists.contains(artistName)) {
        _likedArtists.remove(artistName);
      } else {
        _likedArtists.add(artistName);
      }
    });
  }

  void _onSearchChanged(String query) {
    setState(() {
      _searchQuery = query;
      if (query.isEmpty) {
        _searchResults.clear();
      } else {
        _searchResults.clear();
        _searchResults.addAll(mockEvents.where((event) => 
          event.title.toLowerCase().contains(query.toLowerCase())
        ).toList());
      }
    });
  }
  
  // Harmonized Redirection and Unique Key generation (used for both event detail and search result clicks)
  void _redirectEvent(EventModel event) {
    final String uniqueKey;
    EventModel finalEvent;

    // 1. Determine Event Source for Key Generation
    final satinderIndex = _satinderEvents.indexOf(event);
    if (satinderIndex != -1) {
      // Source: All Events (Local Asset Events)
      uniqueKey = event.title + satinderIndex.toString();
      finalEvent = event;
    } else {
      // Source: Trending/Search Events (Network/Generic Events)
      uniqueKey = event.title + event.imageUrl;
      finalEvent = event;
    }

    // 2. Navigate to Details Screen
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DetailsScreen(
          event: finalEvent,
          likedEvents: _likedEvents, 
          toggleLike: _toggleEventHeart, 
          uniqueKey: uniqueKey, 
        ),
      ),
    ).then((_) {
      // Refresh state after returning from Details Screen to reflect heart toggle
      setState(() {}); 
    });
  }

  // --- BUILD METHODS ---
  @override
  Widget build(BuildContext context) {
    // Determine if search results are currently visible
    final bool isSearchActive = _searchQuery.isNotEmpty && _searchResults.isNotEmpty;

    return Scaffold(
      backgroundColor: AppTheme.scaffoldBackground,
      body: Stack(
        children: [
          SingleChildScrollView(
            child: Column(
              children: [
                // 1. TOP GRADIENT CONTAINER
                Container(
                  padding: const EdgeInsets.only(bottom: 40), 
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0xFFFFF0F0),
                        Color(0xFFFFD7D7),
                      ],
                    ),
                    borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
                  ),
                  child: SafeArea(
                    bottom: false,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // HEADER
                          Row(
                            children: [
                              const Icon(Icons.location_on_outlined, color: AppTheme.textDark),
                              const SizedBox(width: 8),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text("Haldwani", style: Theme.of(context).textTheme.titleMedium),
                                  Text("Uttarakhand, India", style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 11)),
                                ],
                              ),
                              const Spacer(),
                              // "Get Plus" Button
                              Container(
                                constraints: const BoxConstraints(minWidth: 80, maxHeight: 36), 
                                child: ElevatedButton(
                                  onPressed: () {},
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppTheme.primaryColor,
                                    foregroundColor: Colors.white,
                                    elevation: 0,
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(30),
                                    ),
                                  ),
                                  child: const Text(
                                    "Get Plus",
                                    style: TextStyle(
                                      fontSize: 12, 
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              // User Avatar (Now non-interactive)
                              const CircleAvatar(
                                radius: 20,
                                backgroundImage: AssetImage("assets/images/user_avatar.jpg"),
                              ),
                            ],
                          ),

                          const SizedBox(height: 20),

                          // SEARCH BAR - FUNCTIONALITY RESTORED
                          Container(
                            height: 50,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(30),
                              boxShadow: [
                                BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 15, offset: const Offset(0, 5)),
                              ],
                            ),
                            child: Stack(
                              alignment: Alignment.centerLeft,
                              children: [
                                // Actual TextField for typing and searching (Restored)
                                TextField(
                                  controller: _searchController,
                                  onChanged: _onSearchChanged,
                                  textAlignVertical: TextAlignVertical.center,
                                  decoration: InputDecoration(
                                    hintText: "Search for events",
                                    hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 15),
                                    prefixIcon: const Icon(Icons.search, color: Colors.grey),
                                    border: InputBorder.none,
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 20),
                                  ),
                                ),
                              ],
                            ),
                          ),


                          if (isSearchActive)
                            Container(
                              margin: const EdgeInsets.only(top: 10),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 10)],
                              ),
                              child: ListView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: _searchResults.length,
                                itemBuilder: (context, index) {
                                  final event = _searchResults[index];
                                  return ListTile(
                                    title: RichText(
                                      text: TextSpan(
                                        style: const TextStyle(color: Colors.grey, fontSize: 14),
                                        children: _buildHighlightedText(event.title, _searchQuery),
                                      ),
                                    ),
                                    leading: const Icon(Icons.event, size: 20, color: AppTheme.textDark),
                                    onTap: () => _redirectEvent(event),
                                  );
                                },
                              ),
                            ),

                          const SizedBox(height: 30),

                          // PROMO TEXT
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "CENTRAL SQUARE",
                                style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.red.shade900, letterSpacing: 1.0),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                "YOUR NEW\nADDRESS FOR\nGROWTH",
                                style: Theme.of(context).textTheme.displayLarge?.copyWith(color: const Color(0xFF8B3D3D), fontSize: 24, height: 1.1),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // 2. CATEGORIES (SVG Icons)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E1E1E),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.2), blurRadius: 10, offset: const Offset(0, 5))]
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _buildCategoryItem("assets/icons/music.svg", "Music", 0),
                        Container(height: 20, width: 1, color: Colors.grey.shade800),
                        _buildCategoryItem("assets/icons/standup.svg", "Stand-up", 1),
                        Container(height: 20, width: 1, color: Colors.grey.shade800),
                        _buildCategoryItem("assets/icons/poetry.svg", "Poetry", 2),
                        Container(height: 20, width: 1, color: Colors.grey.shade800),
                        _buildCategoryItem("assets/icons/theatre.svg", "Theatre", 3),
                      ],
                    ),
                  ),
                ),

                // 3. MAIN CONTENT
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // --- TRENDING CAROUSEL (Infinite) ---
                    _buildSectionTitle(context, "Trending this week"),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 360, 
                      child: PageView.builder(
                        controller: _trendingController,
                        itemCount: 1000, // Large count for infinite illusion
                        onPageChanged: (index) => setState(() {}),
                        itemBuilder: (context, index) {
                          // Modulo logic for infinite scrolling
                          final eventIndex = index % _trendingEvents.length;
                          final event = _trendingEvents[eventIndex];
                          
                          // The event model now contains the correct local asset path
                          final localAssetPath = event.imageUrl;

                          // Unique key for liking (Title + Network URL)
                          final String uniqueKey = event.title + event.imageUrl;

                          return AnimatedBuilder(
                            animation: _trendingController,
                            builder: (context, child) {
                              double value = 1.0;
                              if (_trendingController.position.haveDimensions) {
                                value = _trendingController.page! - index;
                                value = (1 - (value.abs() * 0.4)).clamp(0.0, 1.0);
                              } else {
                                value = (index == 500) ? 1.0 : 0.6; 
                              }
                              final scale = Curves.easeOut.transform(value);
                              double blur = (1 - value) * 4; 

                              return Transform.scale(
                                scale: scale < 0.8 ? scale * 1.1 : scale,
                                child: ImageFiltered(
                                  imageFilter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
                                  child: GestureDetector(
                                    onTap: () => _redirectEvent(event), // Simplified: model now holds correct image
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 10),
                                      child: _buildTrendingCard(event, localAssetPath, uniqueKey),
                                    ),
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      ),
                    ),

                    const SizedBox(height: 30),

                    // --- ARTISTS ---
                    Center(child: _buildTitleWithBrand(context, "Artists on ")),
                    const SizedBox(height: 16),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.only(left: 20),
                      child: Row(
                        children: [
                          _buildArtistCard("Karan Aujla", "assets/images/artist_1.jpg"),
                          _buildArtistCard("Seedhe Maut", "assets/images/artist_2.jpg"),
                          _buildArtistCard("Arijit Singh", "assets/images/artist_3.jpg"),
                          _buildArtistCard("Diljit Dosanjh", "assets/images/artist_4.jpg"),
                          _buildArtistCard("Arpit Masey", "assets/images/artist_5.jpg"),
                        ],
                      ),
                    ),

                    const SizedBox(height: 30),

                    // --- ALL EVENTS ---
                    Center(child: _buildTitleWithBrand(context, "All Events", isBrand: false)),
                    const SizedBox(height: 16),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.only(left: 20),
                      child: Row(
                        children: _filters.map((filter) {
                           return _buildFilterChip(filter, showIcon: filter == "Filters");
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 16),
                    
                    // Event List (Uses the newly defined _satinderEvents list)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: ListView.builder(
                        physics: const NeverScrollableScrollPhysics(),
                        shrinkWrap: true,
                        itemCount: _satinderEvents.length,
                        itemBuilder: (context, index) {
                          final event = _satinderEvents[index];
                          // Unique key for local asset-based events
                          final String uniqueKey = event.title + index.toString(); 
                          bool isFav = _likedEvents.contains(uniqueKey);
                          
                          return Stack(
                            children: [
                              // 1. The Card Body -> REDIRECTS
                              _buildLocalAssetEventItem(event, event.imageUrl, () => _redirectEvent(event)),
                              
                              // 2. The Heart Icon -> TOGGLES ONLY
                              Positioned(
                                right: 16,
                                top: 16,
                                child: GestureDetector(
                                  onTap: () => _toggleEventHeart(uniqueKey),
                                  behavior: HitTestBehavior.opaque, 
                                  child: Container(
                                    padding: const EdgeInsets.all(8),
                                    child: Icon(
                                      isFav ? Icons.favorite : Icons.favorite_border,
                                      color: isFav ? AppTheme.primaryColor : Colors.grey,
                                      size: 22,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),

                    const SizedBox(height: 20),

                    // --- OFFERS SLIDER ---
                    Center(child: _buildTitleWithBrand(context, "Offers On ")),
                    const SizedBox(height: 16),
                    GestureDetector(
                      onLongPress: () => _offersTimer?.cancel(),
                      onLongPressEnd: (_) => _startAutoSliders(),
                      child: SizedBox(
                        height: 100,
                        child: PageView.builder(
                          controller: _offersController,
                          itemCount: _offerImages.length,
                          itemBuilder: (context, index) {
                            return Container(
                              margin: const EdgeInsets.symmetric(horizontal: 20),
                              padding: const EdgeInsets.all(24),
                              decoration: BoxDecoration(
                                color: const Color(0xFFE8F5E9),
                                borderRadius: BorderRadius.circular(24),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text("10% Cashback", style: Theme.of(context).textTheme.titleLarge?.copyWith(color: const Color(0xFF1B5E20), fontWeight: FontWeight.w800, fontSize: 20)),
                                  const SizedBox(height: 4),
                                  Text("on HDFC Bank Debit & Credit Cards", style: TextStyle(color: const Color(0xFF2E7D32).withValues(alpha: 0.8), fontSize: 12, fontWeight: FontWeight.w500)),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                    ),

                    const SizedBox(height: 30),

                    // --- PROMOTERS ---
                    Center(child: _buildTitleWithBrand(context, "Promoters On ")),
                    const SizedBox(height: 16),
                    GestureDetector(
                      onLongPress: () => _promotersTimer?.cancel(),
                      onLongPressEnd: (_) => _startAutoSliders(),
                      child: SizedBox(
                        height: 160,
                        child: PageView.builder(
                          controller: _promotersController,
                          itemCount: 2,
                          itemBuilder: (context, index) {
                            return Container(
                              margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: const Color(0xFF1B5E20),
                                borderRadius: BorderRadius.circular(24),
                                boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 15, offset: const Offset(0, 8))],
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 70, height: 70,
                                    decoration: BoxDecoration(
                                      border: Border.all(color: Colors.white, width: 3),
                                      borderRadius: BorderRadius.circular(16),
                                      image: const DecorationImage(
                                        image: AssetImage("assets/images/promoter_logo.jpg"),
                                        fit: BoxFit.cover,
                                      )
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        RichText(
                                          text: const TextSpan(
                                            text: "Drix Enter",
                                            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                                            children: [TextSpan(text: "tainment", style: TextStyle(color: Color(0xFF81C784)))],
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        const Text(
                                          "Drix entertainment media is an event company based in Lucknow!",
                                          style: TextStyle(fontSize: 10, color: Colors.white70, height: 1.2),
                                          maxLines: 2,
                                        ),
                                        const SizedBox(height: 12),
                                        Row(
                                          children: [
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
                                              child: const Row(children: [
                                                Text("4.8 ", style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                                                Icon(Icons.star, size: 10, color: Colors.amber),
                                              ]),
                                            ),
                                            const Spacer(),
                                            _buildExploreButton(),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),
                    
                    // --- SEE ALL PROMOTERS ---
                    Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(30),
                          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 4))],
                          border: Border.all(color: Colors.grey.shade100),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text("See All Promoters", style: Theme.of(context).textTheme.titleMedium?.copyWith(fontSize: 14, fontWeight: FontWeight.bold)),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.all(4),
                              decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.black),
                              child: const Icon(Icons.arrow_forward, size: 12, color: Colors.white),
                            )
                          ],
                        ),
                      ),
                    ),
                    
                    const SizedBox(height: 50),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- WIDGET BUILDERS ---

  // Special builder for the list items since we are using local assets not network URLs
  Widget _buildLocalAssetEventItem(EventModel event, String assetPath, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Image
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.asset(
                assetPath,
                height: 100,
                width: 100,
                fit: BoxFit.cover,
                errorBuilder: (ctx, error, stack) => Container(
                  height: 100,
                  width: 100,
                  color: Colors.grey[300],
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "${event.date}, ${event.time}",
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppTheme.primaryColor,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                      // Space for the heart (handled by the overlay stack)
                      const SizedBox(width: 24),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    event.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(height: 1.2, fontSize: 15),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    event.location,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 11),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        event.price,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textDark,
                          fontSize: 13,
                        ),
                      ),
                      SizedBox(
                        height: 32,
                        child: ElevatedButton(
                          onPressed: onTap, // Button also redirects
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.primaryColor,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            elevation: 0,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                          ),
                          child: const Text("Book Now", style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTrendingCard(EventModel event, String localAssetPath, String uniqueKey) {
    bool isLiked = _likedEvents.contains(uniqueKey);
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 15, offset: const Offset(0, 8))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 6,
            child: Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                  // Using Image.asset for the local asset path provided here
                  child: Image.asset(localAssetPath, width: double.infinity, fit: BoxFit.cover, 
                    errorBuilder: (c,e,s) => Container(color: Colors.grey[300])),
                ),
                Positioned(
                  top: 16, right: 16,
                  child: GestureDetector(
                    onTap: () => _toggleEventHeart(uniqueKey), 
                    child: CircleAvatar(
                      backgroundColor: Colors.white.withValues(alpha: 0.9),
                      radius: 18,
                      child: Icon(isLiked ? Icons.favorite : Icons.favorite_border, color: isLiked ? Colors.green : Colors.black, size: 20),
                    ),
                  ),
                )
              ],
            ),
          ),
          Expanded(
            flex: 4,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("${event.date}, ${event.time}", style: const TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.w600, fontSize: 12)),
                      const SizedBox(height: 4),
                      Text(event.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text(event.location, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: Colors.grey[500], fontSize: 12)),
                    ],
                  ),
                  Row(
                    children: [
                      Text(event.price, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      const Spacer(),
                      const Icon(Icons.arrow_outward, color: AppTheme.primaryColor, size: 20),
                    ],
                  )
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildArtistCard(String name, String assetPath) {
    bool isLiked = _likedArtists.contains(name);
    return Padding(
      padding: const EdgeInsets.only(right: 20),
      child: Column(
        children: [
          Stack(
            children: [
              Container(
                width: 70, height: 70,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  image: DecorationImage(
                    image: AssetImage(assetPath),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              Positioned(
                top: 4, right: 4,
                child: GestureDetector(
                  onTap: () => _toggleArtistHeart(name),
                  child: CircleAvatar(
                    radius: 10,
                    backgroundColor: Colors.white.withValues(alpha: 0.8),
                    child: Icon(isLiked ? Icons.favorite : Icons.favorite_border, size: 12, color: isLiked ? Colors.green : Colors.black),
                  ),
                ),
              )
            ],
          ),
          const SizedBox(height: 8),
          Text(name, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  Widget _buildCategoryItem(String iconPath, String label, int index) {
    bool isSelected = index == _selectedCategoryIndex;
    return InkWell(
      onTap: () => setState(() => _selectedCategoryIndex = index), 
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SvgPicture.asset(
            iconPath, 
            height: 28, 
            width: 28,
            colorFilter: ColorFilter.mode(isSelected ? AppTheme.primaryColor : Colors.white, BlendMode.srcIn),
          ),
          const SizedBox(height: 4),
          Text(label, style: TextStyle(fontSize: 10, color: isSelected ? AppTheme.primaryColor : Colors.grey[400], fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, {bool showIcon = false}) {
    bool isSelected = _selectedFilter == label;
    return GestureDetector(
      onTap: () => setState(() => _selectedFilter = label), 
      child: Container(
        margin: const EdgeInsets.only(right: 10),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primaryColor : Colors.white, 
          border: Border.all(color: isSelected ? AppTheme.primaryColor : Colors.grey.shade300),
          borderRadius: BorderRadius.circular(30),
        ),
        child: Row(
          children: [
            if (showIcon) ...[Icon(Icons.tune, size: 16, color: isSelected ? Colors.white : AppTheme.textDark), const SizedBox(width: 8)],
            Text(label, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: isSelected ? Colors.white : Colors.black)),
          ],
        ),
      ),
    );
  }

  List<TextSpan> _buildHighlightedText(String text, String query) {
    List<TextSpan> spans = [];
    String lowerText = text.toLowerCase();
    String lowerQuery = query.toLowerCase();
    int index = lowerText.indexOf(lowerQuery);
    if (index == -1) {
      spans.add(TextSpan(text: text));
    } else {
      if (index > 0) spans.add(TextSpan(text: text.substring(0, index)));
      spans.add(TextSpan(text: text.substring(index, index + query.length), style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold)));
      if (index + query.length < text.length) spans.add(TextSpan(text: text.substring(index + query.length)));
    }
    return spans;
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Center(child: Text("— $title —", style: Theme.of(context).textTheme.titleMedium?.copyWith(color: AppTheme.textGrey)));
  }

  Widget _buildTitleWithBrand(BuildContext context, String prefix, {bool isBrand = true}) {
    return RichText(text: TextSpan(text: "— $prefix", style: Theme.of(context).textTheme.titleMedium?.copyWith(color: AppTheme.textGrey), children: isBrand ? const [TextSpan(text: "Tixoo", style: TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.bold)), TextSpan(text: " —")] : [const TextSpan(text: " —")]));
  }

  Widget _buildExploreButton() {
    return Container(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6), decoration: BoxDecoration(color: AppTheme.primaryColor, borderRadius: BorderRadius.circular(20)), child: const Row(children: [Text("Explore more", style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w600)), SizedBox(width: 4), Icon(Icons.arrow_forward, color: Colors.white, size: 12)]));
  }
}
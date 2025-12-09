import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'App Store Transition',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF000000),
      ),
      home: const HomeScreen(),
    );
  }
}

// --- DATA MODEL ---
class CardData {
  final String title;
  final String subtitle;
  final String image;
  final String description;
  final Color titleColor;

  CardData({
    required this.title,
    required this.subtitle,
    required this.image,
    required this.description,
    this.titleColor = Colors.white,
  });
}

// --- 1. REUSABLE CARD WIDGET (Use this in your ListView) ---
class AppStoreCard extends StatelessWidget {
  final CardData data;
  final String heroTag;
  final Widget detailPageContent; // The content to show when opened

  const AppStoreCard({
    super.key,
    required this.data,
    required this.heroTag,
    required this.detailPageContent,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      child: GestureDetector(
        onTap: () {
          Navigator.of(context).push(
            PageRouteBuilder(
              opaque: false, // Key for the "pop up" feel
              transitionDuration: const Duration(milliseconds: 700),
              reverseTransitionDuration: const Duration(milliseconds: 600),
              pageBuilder: (context, animation, secondaryAnimation) {
                return FadeTransition(
                  opacity: animation,
                  child: AppStoreDetailPage(
                    heroTag: heroTag,
                    data: data,
                    content: detailPageContent,
                  ),
                );
              },
            ),
          );
        },
        child: Hero(
          tag: heroTag,
          createRectTween: (begin, end) =>
              MaterialRectCenterArcTween(begin: begin, end: end),
          child: _CardDesign(data: data, isExpanded: false),
        ),
      ),
    );
  }
}

// --- 2. REUSABLE DETAIL PAGE (The Destination) ---
class AppStoreDetailPage extends StatefulWidget {
  final String heroTag;
  final CardData data;
  final Widget content;

  const AppStoreDetailPage({
    super.key,
    required this.heroTag,
    required this.data,
    required this.content,
  });

  @override
  State<AppStoreDetailPage> createState() => _AppStoreDetailPageState();
}

class _AppStoreDetailPageState extends State<AppStoreDetailPage> {
  // Delay content rendering slightly to allow Hero to fly first
  bool _showContent = false;

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 200), () {
      if (mounted) setState(() => _showContent = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black, // Must match app background
      body: CustomScrollView(
        slivers: [
          // The Header (Expands from the List Card)
          SliverAppBar(
            expandedHeight: 450.0,
            automaticallyImplyLeading: false,
            backgroundColor: Colors.transparent,
            stretch: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                children: [
                  Hero(
                    tag: widget.heroTag,
                    createRectTween: (begin, end) =>
                        MaterialRectCenterArcTween(begin: begin, end: end),
                    child: _CardDesign(data: widget.data, isExpanded: true),
                  ),
                  // Close Button
                  Positioned(
                    top: 50,
                    right: 20,
                    child: GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: const BoxDecoration(
                          color: Colors.black45,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.close, color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // The Content (Passed from parent)
          if (_showContent)
            SliverToBoxAdapter(
              child: FadeTransition(
                opacity: const AlwaysStoppedAnimation(1),
                // You could add a separate animation controller here for the text
                child: Container(
                  color: Colors.black, // Ensure background is solid behind text
                  padding: const EdgeInsets.all(20.0),
                  child: widget.content,
                ),
              ),
            )
          else
            const SliverToBoxAdapter(child: SizedBox(height: 500)),
        ],
      ),
    );
  }
}

// --- 3. INTERNAL CARD DESIGN (Shared UI) ---
// This ensures the Card looks exactly the same in List and Detail views
class _CardDesign extends StatelessWidget {
  final CardData data;
  final bool isExpanded;

  const _CardDesign({required this.data, required this.isExpanded});

  @override
  Widget build(BuildContext context) {
    return Material(
      type: MaterialType.transparency,
      child: Container(
        // In list view: fixed height. In detail view: fills SliverAppBar
        height: isExpanded ? null : 400,
        width: double.infinity,
        decoration: BoxDecoration(
          color: const Color(0xFF2A2A2A),
          borderRadius: BorderRadius.circular(isExpanded ? 0 : 20),
          image: DecorationImage(
            image: NetworkImage(data.image),
            fit: BoxFit.cover,
          ),
          boxShadow: const [
            BoxShadow(
              color: Colors.black54,
              blurRadius: 15,
              offset: Offset(0, 8),
            ),
          ],
        ),
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colors.transparent, Colors.black87],
              stops: [0.6, 1.0],
            ),
          ),
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                data.subtitle.toUpperCase(),
                style: const TextStyle(
                  color: Colors.grey,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                data.title,
                style: TextStyle(
                  color: data.titleColor,
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  height: 1.1,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                data.description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.white70, fontSize: 16),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// --- 4. IMPLEMENTATION (Home Screen) ---

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Define your data here
    final List<CardData> cards = [
      CardData(
        title: "Synthwave \nHorizon",
        subtitle: "New Release",
        description: "Experience the retro-future aesthetic with these beats.",
        image:
            "https://images.unsplash.com/photo-1535905557558-afc4877a26fc?ixlib=rb-1.2.1&auto=format&fit=crop&w=800&q=80",
      ),
      CardData(
        title: "Midnight \nJazz Club",
        subtitle: "Curated Playlist",
        description: "Smooth saxophone and deep bass for late nights.",
        image:
            "https://images.unsplash.com/photo-1511192336575-5a79af67a629?ixlib=rb-1.2.1&auto=format&fit=crop&w=800&q=80",
      ),
      CardData(
        title: "Urban \nExploration",
        subtitle: "Trending",
        description: "The sound of the city. Concrete and rhythm.",
        image:
            "https://images.unsplash.com/photo-1470225620780-dba8ba36b745?ixlib=rb-1.2.1&auto=format&fit=crop&w=800&q=80",
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Today',
          style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: ListView.builder(
        itemCount: cards.length,
        itemBuilder: (context, index) {
          final card = cards[index];

          return AppStoreCard(
            key: ValueKey(index), // Good practice
            heroTag: 'card_$index', // Unique tag for each card
            data: card,
            // Pass whatever complex content you want for the "Below the header" area
            detailPageContent: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "More about ${card.title}",
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  "Lorem ipsum dolor sit amet, consectetur adipiscing elit. Sed do eiusmod tempor incididunt ut labore et dolore magna aliqua. Ut enim ad minim veniam, quis nostrud exercitation ullamco laboris nisi ut aliquip ex ea commodo consequat. \n\nDuis aute irure dolor in reprehenderit in voluptate velit esse cillum dolore eu fugiat nulla pariatur. Excepteur sint occaecat cupidatat non proident, sunt in culpa qui officia deserunt mollit anim id est laborum.",
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 20),
                Container(
                  height: 200,
                  color: Colors.grey[900],
                  child: const Center(
                    child: Icon(Icons.music_video, color: Colors.white54),
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  "Sed ut perspiciatis unde omnis iste natus error sit voluptatem accusantium doloremque laudantium, totam rem aperiam.",
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey,
                    height: 1.5,
                  ),
                ),
                // Add more fake content to allow scrolling
                const SizedBox(height: 300),
              ],
            ),
          );
        },
      ),
    );
  }
}

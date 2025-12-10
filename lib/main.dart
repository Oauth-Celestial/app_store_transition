import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Customizable App Store Transition',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF000000),
      ),
      home: const HomeScreen(),
    );
  }
}

// =============================================================================
//  1. THE REUSABLE TRANSITION WIDGET (Handles Hero and Navigation)
// =============================================================================

class AppStoreTransitionCard extends StatelessWidget {
  final String heroTag;

  /// The widget displayed in the list (Collapsed state)
  final WidgetBuilder closedBuilder;

  /// The widget displayed in the App Bar when opened (Expanded state)
  final WidgetBuilder headerBuilder;

  /// The content displayed below the header when opened
  final WidgetBuilder bodyBuilder;

  /// Height of the expanded header (default: 450)
  final double expandedHeaderHeight;

  /// The duration before the body content becomes visible after the Hero animation starts.
  final Duration contentEntranceDuration;

  const AppStoreTransitionCard({
    super.key,
    required this.heroTag,
    required this.closedBuilder,
    required this.headerBuilder,
    required this.bodyBuilder,
    this.expandedHeaderHeight = 450.0,
    // New default duration for content entrance (200ms after Hero flight)
    this.contentEntranceDuration = const Duration(milliseconds: 300),
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          PageRouteBuilder(
            opaque: false,
            transitionDuration: const Duration(milliseconds: 700),
            // Increased duration for the reverse animation to accommodate the elastic bounce
            reverseTransitionDuration: const Duration(milliseconds: 1000),
            pageBuilder: (context, animation, secondaryAnimation) {
              return FadeTransition(
                opacity: animation,
                child: _AppStoreDestinationPage(
                  heroTag: heroTag,
                  headerBuilder: headerBuilder,
                  bodyBuilder: bodyBuilder,
                  expandedHeaderHeight: expandedHeaderHeight,
                  contentEntranceDuration: contentEntranceDuration,
                  // Pass the reverse animation for the elastic effect
                  reverseAnimation: secondaryAnimation,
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
        child: Material(
          type: MaterialType.transparency,
          child: closedBuilder(context),
        ),
      ),
    );
  }
}

// =============================================================================
//  2. THE DESTINATION PAGE (Private Internal Helper)
// =============================================================================

class _AppStoreDestinationPage extends StatefulWidget {
  final String heroTag;
  final WidgetBuilder headerBuilder;
  final WidgetBuilder bodyBuilder;
  final double expandedHeaderHeight;
  final Duration contentEntranceDuration;
  final Animation<double> reverseAnimation; // Added for the close bounce

  const _AppStoreDestinationPage({
    required this.heroTag,
    required this.headerBuilder,
    required this.bodyBuilder,
    required this.expandedHeaderHeight,
    required this.contentEntranceDuration,
    required this.reverseAnimation,
  });

  @override
  State<_AppStoreDestinationPage> createState() =>
      _AppStoreDestinationPageState();
}

class _AppStoreDestinationPageState extends State<_AppStoreDestinationPage> {
  // Delay for body content visibility
  bool _showContent = false;

  // Animation for the elastic effect on dismissal
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();

    // 1. Start body content visibility after the custom delay
    Future.delayed(widget.contentEntranceDuration, () {
      if (mounted) setState(() => _showContent = true);
    });

    // 2. Initialize the scale animation for the closing bounce
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.9).animate(
      // Apply the spring/elastic curve to the *reverse* transition animation
      CurvedAnimation(
        parent: widget.reverseAnimation,
        curve: Curves.elasticOut,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Wrap the entire screen body in an AnimatedBuilder to handle the scale transform
    return AnimatedBuilder(
      animation: widget.reverseAnimation,
      builder: (context, child) {
        // Scale the entire page down slightly as the reverse animation begins,
        // using the elastic curve for the bounce back effect.
        return Transform.scale(scale: _scaleAnimation.value, child: child);
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        body: CustomScrollView(
          slivers: [
            SliverAppBar(
              expandedHeight: widget.expandedHeaderHeight,
              automaticallyImplyLeading: false,
              backgroundColor: Colors.transparent,
              stretch: true,
              flexibleSpace: FlexibleSpaceBar(
                background: Stack(
                  fit: StackFit.expand,
                  children: [
                    Hero(
                      tag: widget.heroTag,
                      createRectTween: (begin, end) =>
                          MaterialRectCenterArcTween(begin: begin, end: end),
                      child: Material(
                        type: MaterialType.transparency,
                        child: widget.headerBuilder(context),
                      ),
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
                          child: const Icon(
                            Icons.close,
                            color: Colors.white,
                            size: 24,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // The Body Content (Fades in after delay)
            if (_showContent)
              SliverToBoxAdapter(
                // Use TweenAnimationBuilder to fade/slide the content in
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0.0, end: 1.0),
                  duration: const Duration(milliseconds: 400),
                  curve: Curves.easeOut,
                  builder: (context, value, child) {
                    return Opacity(
                      opacity: value,
                      child: Transform.translate(
                        offset: Offset(0, 50 * (1 - value)), // Slide up 50px
                        child: child,
                      ),
                    );
                  },
                  child: widget.bodyBuilder(context),
                ),
              )
            else
              const SliverToBoxAdapter(child: SizedBox(height: 1000)),
          ],
        ),
      ),
    );
  }
}

// =============================================================================
//  3. EXAMPLE USAGE
// =============================================================================

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Today"),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // --- EXAMPLE 1: Standard Image Card with Default Delay ---
          AppStoreTransitionCard(
            heroTag: "card_1",
            closedBuilder: (context) => const CustomCardDesign(
              title: "Synthwave",
              height: 400,
              isRounded: true,
              image:
                  "https://images.unsplash.com/photo-1535905557558-afc4877a26fc?ixlib=rb-1.2.1&auto=format&fit=crop&w=800&q=80",
            ),
            headerBuilder: (context) => const CustomCardDesign(
              title: "Synthwave",
              isRounded: false,
              image:
                  "https://images.unsplash.com/photo-1535905557558-afc4877a26fc?ixlib=rb-1.2.1&auto=format&fit=crop&w=800&q=80",
            ),
            bodyBuilder: (context) => const SampleContent(),
          ),

          const SizedBox(height: 20),

          // --- EXAMPLE 2: Minimal Card with a QUICKER DELAY ---
          AppStoreTransitionCard(
            heroTag: "card_2",
            expandedHeaderHeight: 300,
            contentEntranceDuration: const Duration(
              milliseconds: 150,
            ), // Custom, faster delay

            closedBuilder: (context) => Container(
              height: 200,
              decoration: BoxDecoration(
                color: Colors.blueAccent,
                borderRadius: BorderRadius.circular(20),
              ),
              alignment: Alignment.center,
              child: const Text(
                "Minimal Card",
                style: TextStyle(
                  fontSize: 30,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            headerBuilder: (context) => Container(
              color: Colors.blueAccent,
              alignment: Alignment.center,
              child: const Text(
                "Minimal Header",
                style: TextStyle(
                  fontSize: 40,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            bodyBuilder: (context) => const Padding(
              padding: EdgeInsets.all(20.0),
              child: Text(
                "This card's body loads faster (150ms delay).",
                style: TextStyle(color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// --- Helper Widget for the Example (Your Design) ---
class CustomCardDesign extends StatelessWidget {
  final String title;
  final String image;
  final bool isRounded;
  final double? height;

  const CustomCardDesign({
    super.key,
    required this.title,
    required this.image,
    required this.isRounded,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFF2A2A2A),
        borderRadius: BorderRadius.circular(isRounded ? 20 : 0),
        image: DecorationImage(image: NetworkImage(image), fit: BoxFit.cover),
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
        alignment: Alignment.bottomLeft,
        child: Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 32,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}

// --- Helper for Body Content ---
class SampleContent extends StatelessWidget {
  const SampleContent({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "About this Album",
            style: TextStyle(
              color: Colors.grey,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            "Lorem ipsum dolor sit amet, consectetur adipiscing elit. Sed do eiusmod tempor incididunt ut labore et dolore magna aliqua.",
            style: TextStyle(color: Colors.white, fontSize: 16, height: 1.5),
          ),
          const SizedBox(height: 20),
          ...List.generate(
            10,
            (index) => ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Text(
                "${index + 1}",
                style: const TextStyle(color: Colors.grey, fontSize: 16),
              ),
              title: Text(
                "Track Title ${index + 1}",
                style: const TextStyle(color: Colors.white),
              ),
              trailing: const Icon(Icons.more_horiz, color: Colors.grey),
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';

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

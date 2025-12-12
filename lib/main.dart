import 'package:app_store_transition/app_store_transition/app_store_transition_card.dart';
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
        padding: const EdgeInsets.all(10),
        children: [
          // --- EXAMPLE 1: Standard Image Card with Custom titleWidget ---
          AppStoreTransitionCard(
            heroTag: "card_1",
            closedBuilder: (context) => const CustomCardDesign(
              // Using the new titleWidget to display a custom layout
              titleWidget: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    "Synthwave Journey",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              height: 400,
              isRounded: true,
              image:
                  "https://images.unsplash.com/photo-1535905557558-afc4877a26fc?ixlib=rb-1.2.1&auto=format&fit=crop&w=800&q=80",
            ),
            headerBuilder: (context) => const CustomCardDesign(
              // Using a simpler titleWidget for the header
              titleWidget: Text(
                "Synthwave Journey",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                ),
              ),
              isRounded: false,
              image:
                  "https://images.unsplash.com/photo-1535905557558-afc4877a26fc?ixlib=rb-1.2.1&auto=format&fit=crop&w=800&q=80",
            ),
            bodyBuilder: (context) => const SampleContent(),
          ),

          const SizedBox(height: 20),

          // --- EXAMPLE 2: Minimal Card (reverted to original for simple text) ---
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

          SizedBox(height: 10),

          AppStoreTransitionCard(
            heroTag: "my-card",
            closedBuilder: (context) {
              return Container(
                alignment: Alignment.center,
                height: 300,
                color: Colors.green,
                child: Text("Testing Card"),
              );
            },
            headerBuilder: (context) {
              return Container(
                alignment: Alignment.center,
                height: 300,
                color: Colors.green,
                child: Text("Testing Card"),
              );
            },
            bodyBuilder: (context) {
              return Column(
                children: [
                  ListView.builder(
                    shrinkWrap: true,
                    physics: NeverScrollableScrollPhysics(),
                    itemBuilder: (context, index) {
                      return Container(height: 50, color: Colors.red);
                    },
                  ),
                ],
              );
            },
            expandedHeaderHeight: 200,
          ),
        ],
      ),
    );
  }
}

class CustomCardDesign extends StatelessWidget {
  // New: A widget to display, which is optional
  final Widget? titleWidget;
  // Kept: An optional String for simple text titles (for backward compatibility)
  final String? titleText;
  final String image;
  final bool isRounded;
  final double? height;

  const CustomCardDesign({
    super.key,
    this.titleWidget, // Accept the custom widget
    this.titleText, // Accept the simple text
    required this.image,
    required this.isRounded,
    this.height,
  }) : assert(
         titleWidget != null || titleText != null,
         'Either titleWidget or titleText must be provided.',
       );

  @override
  Widget build(BuildContext context) {
    // Determine the content to display at the bottom left
    final Widget content =
        titleWidget ??
        Text(
          // Use titleText if titleWidget is null
          titleText!,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 32,
            fontWeight: FontWeight.bold,
          ),
        );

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
        child: content, // Use the determined 'content' widget
      ),
    );
  }
}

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

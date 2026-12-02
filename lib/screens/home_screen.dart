import 'package:flutter/material.dart';
import '../widgets/top_bar.dart';
import '../widgets/hero_section.dart';
import '../widgets/stats_section.dart';
import '../widgets/features_section.dart';
import '../widgets/plans_section.dart';
import '../widgets/footer_section.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final mediaPadding = MediaQuery.of(context).padding;

    return Scaffold(
      // El degradado de fondo lo pone main.dart.
      backgroundColor: Colors.transparent,
      appBar: TopBar(topPadding: mediaPadding.top),
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(16, 16, 16, 28 + mediaPadding.bottom),
        child: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            HeroSection(),
            SizedBox(height: 28),
            StatsSection(),
            SizedBox(height: 28),
            FeaturesSection(),
            SizedBox(height: 28),
            PlansSection(),
            SizedBox(height: 28),
            FooterSection(),
          ],
        ),
      ),
    );
  }
}

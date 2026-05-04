// lib/view/getstarted/widgets/getstarted_widgets.dart
import 'package:flutter/material.dart';

class GetStartedLogoSection extends StatelessWidget {
  const GetStartedLogoSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Arabic Text "ساعي"
          const Text(
            'ساعي',
            style: TextStyle(
              fontSize: 64,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              fontFamily: 'NotoNaskhArabic', // Add Arabic font in pubspec.yaml
            ),
          ),
          
          const SizedBox(height: 20),
          
          // SA'I logo/typography
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withOpacity(0.3)),
            ),
            child: const Text(
              "SA'I",
              style: TextStyle(
                fontSize: 48,
                fontWeight: FontWeight.w900,
                color: Colors.white,
                letterSpacing: 3,
              ),
            ),
          ),
        ],
      ),
    );
  }
}



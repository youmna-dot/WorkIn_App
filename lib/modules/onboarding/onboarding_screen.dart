// modules/onboarding/onboarding_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:introduction_screen/introduction_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workin/modules/auth/login/login_screen.dart';

class OnboardingScreen extends StatelessWidget {
  final VoidCallback? onComplete; 
  const OnboardingScreen({super.key, this.onComplete});

  void _onIntroEnd(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('hasSeenOnboarding', true);
    onComplete?.call(); 

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  
  Widget _buildImage(String assetName) {
    return Center(
      child: Image.asset(
        'assets/images/$assetName',
        width: 250,
        fit: BoxFit.contain,
      ),
    );
  }

  PageViewModel _buildPage({
    required String title,
    required String body,
    required String imageName,
  }) {
    return PageViewModel(
      titleWidget: Padding(
        padding: const EdgeInsets.only(top: 20),
        child: Text(
          title,
          style: GoogleFonts.poppins(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF1E3A8A),
          ),
          textAlign: TextAlign.center,
        ),
      ),
      bodyWidget: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Text(
          body,
          style: GoogleFonts.poppins(
            fontSize: 15,
            color: const Color(0xFF4B5563),
            height: 1.5,
          ),
          textAlign: TextAlign.center,
        ),
      ),
      image: _buildImage(imageName),
      decoration: const PageDecoration(
        pageColor: Colors.white,
        imageFlex: 2,
        bodyFlex: 1,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return IntroductionScreen(
      onDone: () => _onIntroEnd(context),
      onSkip: () => _onIntroEnd(context),
      showSkipButton: true,
      skip: Text(
        'Skip',
        style: GoogleFonts.poppins(
          fontWeight: FontWeight.w500,
          color: const Color(0xFF1E3A8A),
        ),
      ),
      next: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: const Color(0xFF06B6D4),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          'Next',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
      ),
      done: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: const Color(0xFF06B6D4),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Center(
          child: Text(
            'Start',
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.w600,
              fontSize: 16,
              color: Colors.white,
            ),
            overflow: TextOverflow.ellipsis,
            softWrap: false,
          ),
        ),
      ),
      dotsDecorator: DotsDecorator(
        size: const Size(8, 8),
        color: const Color(0xFF9CA3AF),
        activeSize: const Size(24, 8),
        activeColor: const Color(0xFF06B6D4),
        activeShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(25.0),
        ),
      ),
      globalBackgroundColor: Colors.white,
      pages: [
        _buildPage(
          title: "Find Your Opportunity",
          body:
              "Discover thousands of job opportunities tailored for your skills and experience.",
          imageName: "image1.png",
        ),
        _buildPage(
          title: "Hire Top Talent",
          body:
              "Post your job and connect with professional freelancers from around the world.",
          imageName: "image2.png",
        ),
        _buildPage(
          title: "Manage Your Work",
          body:
              "Assign tasks, track progress, and collaborate seamlessly all in one place.",
          imageName: "image3.png",
        ),
      ],
    );
  }
}
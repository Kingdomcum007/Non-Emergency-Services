// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../controllers/auth_controller.dart';
import '../widgets/app_header.dart';
import '../widgets/service_tile.dart';
import '../widgets/emergency_banner.dart';
import 'appointment_screen.dart';
import 'medical_history_screen.dart';
import 'message_list_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _navIndex = 0;
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: 0);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onTabTapped(int index) {
    setState(() => _navIndex = index);
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void _switchToTab(int index) => _onTabTapped(index);

  Widget _buildHomeTab(BuildContext context) {
    final name = context.watch<AuthController>().displayName;
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        CyanHeader(
          title: 'Home',
          welcomeName: name.isEmpty ? 'Guest' : name,
          onSettings: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const SettingsScreen()),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Service',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.cyanPanel,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        ServiceTile(
                          icon: Icons.calendar_today,
                          label: 'Appointment',
                          onTap: () => _switchToTab(1),
                        ),
                        ServiceTile(
                          icon: Icons.history,
                          label: 'Medical History',
                          onTap: () => _switchToTab(2),
                        ),
                        ServiceTile(
                          icon: Icons.message,
                          label: 'Message',
                          onTap: () => _switchToTab(3),
                        ),
                      ],
                    ),                    
                  ],
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'News/Event',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.cyanPanel,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _newsCard(
                            image: 'assets/images/blood_donation.png',
                            title: 'Blood Donation',
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _newsCard(
                            image: 'assets/images/health_checkup.png',
                            title: 'Health Check-up',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerRight,
                      child: _pill(context, 'More >', () {
                        showDialog(
                          context: context,
                          builder: (dialogContext) => AlertDialog(
                            title: const Text('News & Events'),
                            content: SizedBox(
                              width: double.maxFinite,
                              height: 400,
                              child: ListView(
                                children: [
                                  _eventDetailCard(
                                    image: 'assets/images/blood_donation.png',
                                    title: 'Blood Donation Day',
                                    date: '20 December 2026',
                                    description: 'Donate blood and help save lives.',
                                  ),
                                  const SizedBox(height: 12),
                                  _eventDetailCard(
                                    image: 'assets/images/health_checkup.png',
                                    title: 'Free Health Check-up',
                                    date: '25 December 2026',
                                    description: 'Take care of your health with a basic screening.',
                                  ),
                                  const SizedBox(height: 12),
                                  _eventDetailCard(
                                    image: 'assets/images/vaccination.png',
                                    title: 'Vaccination Drive',
                                    date: '28 December 2026',
                                    description: 'Protect yourself and your community.',
                                  ),
                                  const SizedBox(height: 12),
                                  _eventDetailCard(
                                    image: 'assets/images/healthy_living.png',
                                    title: 'Healthy Living Seminar',
                                    date: '30 December 2026',
                                    description: 'Learn tips for a healthier lifestyle.',
                                  ),
                                ],
                              ),
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(dialogContext),
                                child: const Text('Close'),
                              ),
                            ],
                          ),
                        );
                      }),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              const EmergencyBanner(),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundGrey,
      body: PageView(
        controller: _pageController,
        physics: const BouncingScrollPhysics(),
        onPageChanged: (i) => setState(() => _navIndex = i),
        children: [
          _buildHomeTab(context),
          const AppointmentScreen(),
          const MedicalHistoryScreen(),
          const MessageListScreen(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _navIndex,
        onTap: _onTabTapped,
        backgroundColor: AppColors.primaryCyan,
        selectedItemColor: Colors.black,
        unselectedItemColor: Colors.black,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_today),
            label: 'Appointment',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.history),
            label: 'Medical History',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.message), label: 'Message'),
        ],
      ),
    );
  }

  Widget _pill(BuildContext context, String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: AppColors.secondaryBlue,
          ),
        ),
      ),
    );
  }

  Widget _newsCard({
    required String image,
    required String title,
  }) {
    return Container(
      height: 130,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
    child: Column(
      children: [
        Expanded(
          child: ClipRRect(
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(12),
            ),
            child: Image.asset(
              image,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(8),
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    ),
  );
}

  Widget _eventDetailCard({
    required String image,
    required String title,
    required String date,
    required String description,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cyanPanel,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(12),
            ),
            child: Image.asset(
              image,
              width: double.infinity,
              height: 140,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  height: 140,
                  color: AppColors.backgroundGrey,
                  child: const Center(
                    child: Icon(Icons.broken_image, size: 40),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  date,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.secondaryBlue,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  description,
                  style: const TextStyle(fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

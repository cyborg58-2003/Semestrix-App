import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../widgets/ad_banner_widget.dart';
import 'timetable_screen.dart';
import 'subjects_screen.dart';
import 'quizzes_screen.dart';
import 'assignments_screen.dart';
import 'tasks_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  int _currentIndex = 0;
  bool _isDarkMode = false;
  late FirestoreService _firestoreService;
  late Future<void> _initialization;
  late List<Widget> _screens;
  late AnimationController _fabAnimationController;
  late Animation<double> _fabAnimation;
  late Stream<DateTime> _timeStream;

  // Banner Ad variable
  BannerAd? _bannerAd;

  final GlobalKey<TimetableScreenState> _timetableKey = GlobalKey();
  final GlobalKey<TasksScreenState> _tasksKey = GlobalKey();

  final List<String> _screenTitles = ['Timetable', 'Subjects', 'Quizzes', 'Assignments', 'Tasks', 'Profile'];
  final List<IconData> _screenIcons = [Icons.calendar_today_rounded, Icons.book_rounded, Icons.quiz_rounded, Icons.assignment_rounded, Icons.task_alt_rounded, Icons.person_rounded];
  final List<Color> _screenColors = [const Color(0xFF5C6BC0), const Color(0xFF00897B), const Color(0xFF7B1FA2), const Color(0xFF0097A7), const Color(0xFFF57C00), const Color(0xFFC62828)];

  @override
  void initState() {
    super.initState();
    _initialization = _initializeService();
    _fabAnimationController = AnimationController(duration: const Duration(milliseconds: 400), vsync: this);
    _fabAnimation = CurvedAnimation(parent: _fabAnimationController, curve: Curves.easeOut);
    _fabAnimationController.forward();
    _timeStream = Stream.periodic(const Duration(seconds: 1), (_) => DateTime.now());
    
    // Initialize and load the test ad
    _loadTestAd();
  }

  void _loadTestAd() {
    _bannerAd = BannerAd(
      // Using official Google Test IDs
      adUnitId: Platform.isAndroid 
          ? 'ca-app-pub-3940256099942544/6300978111' 
          : 'ca-app-pub-3940256099942544/2934735716',
      request: const AdRequest(),
      size: AdSize.banner,
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          setState(() {});
        },
        onAdFailedToLoad: (ad, error) {
          ad.dispose(); //
          debugPrint('BannerAd failed to load: $error');
        },
      ),
    )..load();
  }

  @override
  void dispose() {
    _fabAnimationController.dispose();
    _bannerAd?.dispose(); // Always dispose ads to avoid memory leaks
    super.dispose();
  }

  Future<void> _initializeService() async {
    final authService = Provider.of<AuthService>(context, listen: false);
    final currentUser = authService.currentUser;
    if (currentUser == null) throw Exception('User not authenticated');
    final userId = currentUser.uid;
    _firestoreService = FirestoreService(userId);
    _screens = [
      TimetableScreen(key: _timetableKey, firestoreService: _firestoreService),
      SubjectsScreen(firestoreService: _firestoreService),
      QuizzesScreen(firestoreService: _firestoreService),
      AssignmentsScreen(firestoreService: _firestoreService),
      TasksScreen(key: _tasksKey, firestoreService: _firestoreService),
      ProfileScreen(firestoreService: _firestoreService),
    ];
  }

  void _onTabTapped(int index) {
    setState(() => _currentIndex = index);
    _fabAnimationController.reset();
    _fabAnimationController.forward();
  }

  bool _shouldShowFAB() => _currentIndex != 5;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _initialization,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(
            backgroundColor: _isDarkMode ? const Color(0xFF0A0E27) : Colors.grey.shade50,
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(color: _screenColors[0]),
                  const SizedBox(height: 28),
                  Text('Loading UniMate...', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600, color: _isDarkMode ? Colors.white : Colors.grey.shade700)),
                ],
              ),
            ),
          );
        }

        if (snapshot.hasError) {
          return Scaffold(
            backgroundColor: _isDarkMode ? const Color(0xFF0A0E27) : Colors.grey.shade50,
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 100, color: Colors.red.shade300),
                  const SizedBox(height: 20),
                  Text('Error loading app', style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.bold, color: _isDarkMode ? Colors.white : Colors.grey.shade900)),
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Text('${snapshot.error}', style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey.shade600), textAlign: TextAlign.center),
                  ),
                ],
              ),
            ),
          );
        }

        return Theme(
          data: _isDarkMode 
            ? ThemeData.dark().copyWith(
                scaffoldBackgroundColor: const Color(0xFF0A0E27),
                primaryColor: _screenColors[_currentIndex],
                brightness: Brightness.dark,
              )
            : ThemeData.light().copyWith(
                scaffoldBackgroundColor: Colors.grey.shade50,
                primaryColor: _screenColors[_currentIndex],
                brightness: Brightness.light,
              ),
          child: Scaffold(
            backgroundColor: _isDarkMode ? const Color(0xFF0A0E27) : Colors.grey.shade50,
            body: Column(
              children: [
                SafeArea(bottom: false, child: _buildCustomAppBar()),
                Expanded(child: IndexedStack(index: _currentIndex, children: _screens)),
                const AdBannerWidget(),
              ],
            ),
            floatingActionButton: _shouldShowFAB()
                ? ScaleTransition(
                    scale: _fabAnimation,
                    child: FloatingActionButton.extended(
                      backgroundColor: _screenColors[_currentIndex],
                      elevation: 8,
                      heroTag: 'mainFAB',
                      icon: const Icon(Icons.add_rounded, color: Colors.white, size: 24),
                      label: Text(_getFABLabel(), style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14)),
                      onPressed: () => _showAddDialog(context, _currentIndex),
                    ),
                  )
                : null,
            bottomNavigationBar: _buildModernBottomNav(),
          ),
        );
      },
    );
  }

  Widget _buildCustomAppBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
      decoration: BoxDecoration(
        color: _isDarkMode ? const Color(0xFF1A1F3A) : Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: _screenColors[_currentIndex].withOpacity(0.15),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(_screenIcons[_currentIndex], color: _screenColors[_currentIndex], size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_screenTitles[_currentIndex], style: GoogleFonts.poppins(fontWeight: FontWeight.w800, fontSize: 24, color: _isDarkMode ? Colors.white : Colors.grey.shade900, height: 1.1)),
                Text(_getSubtitle(), style: GoogleFonts.poppins(fontSize: 12, color: _isDarkMode ? Colors.grey.shade400 : Colors.grey.shade600, height: 1.1)),
              ],
            ),
          ),
          StreamBuilder<DateTime>(
            stream: _timeStream,
            builder: (context, snapshot) {
              final now = snapshot.data ?? DateTime.now();
              return Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: _screenColors[_currentIndex],
                    ),
                  ),
                  const SizedBox(height: 2),
                  GestureDetector(
                    onTap: () => setState(() => _isDarkMode = !_isDarkMode),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: _isDarkMode ? Colors.black26 : Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(_isDarkMode ? Icons.dark_mode : Icons.light_mode, size: 13, color: _screenColors[_currentIndex]),
                          const SizedBox(width: 3),
                          Text(_isDarkMode ? 'Dark' : 'Light', style: GoogleFonts.poppins(fontSize: 9, fontWeight: FontWeight.w600, color: _screenColors[_currentIndex])),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
          if (_currentIndex != 5) const SizedBox(width: 12),
          if (_currentIndex != 5)
            GestureDetector(
              onTap: () => setState(() => _currentIndex = 5),
              child: Consumer<AuthService>(
                builder: (context, authService, _) {
                  final user = authService.currentUser;
                  final avatarLetter = (user?.displayName?.isNotEmpty == true) ? user!.displayName![0].toUpperCase() : (user?.email?.isNotEmpty == true) ? user!.email![0].toUpperCase() : 'U';
                  return Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: _screenColors[_currentIndex].withOpacity(0.2),
                      shape: BoxShape.circle,
                      border: Border.all(color: _screenColors[_currentIndex], width: 2),
                    ),
                    child: Center(
                      child: Text(avatarLetter, style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w800, color: _screenColors[_currentIndex])),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildModernBottomNav() {
    return Container(
      decoration: BoxDecoration(
        color: _isDarkMode ? const Color(0xFF1A1F3A) : Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 16,
            offset: const Offset(0, -2),
          ),
        ],
        borderRadius: const BorderRadius.only(topLeft: Radius.circular(20), topRight: Radius.circular(20)),
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.only(topLeft: Radius.circular(20), topRight: Radius.circular(20)),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: _onTabTapped,
          type: BottomNavigationBarType.fixed,
          backgroundColor: _isDarkMode ? const Color(0xFF1A1F3A) : Colors.white,
          selectedItemColor: _screenColors[_currentIndex],
          unselectedItemColor: _isDarkMode ? Colors.grey.shade500 : Colors.grey.shade400,
          selectedLabelStyle: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w700),
          unselectedLabelStyle: GoogleFonts.poppins(fontSize: 10),
          elevation: 0,
          items: List.generate(
            6,
            (index) => BottomNavigationBarItem(
              icon: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                padding: EdgeInsets.all(_currentIndex == index ? 8 : 4),
                decoration: BoxDecoration(
                  color: _currentIndex == index ? _screenColors[index].withOpacity(0.15) : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(_screenIcons[index], size: _currentIndex == index ? 26 : 22),
              ),
              label: _screenTitles[index],
            ),
          ),
        ),
      ),
    );
  }

  String _getFABLabel() {
    switch (_currentIndex) {
      case 0: return 'Add Class';
      case 1: return 'Add Subject';
      case 2: return 'Add Quiz';
      case 3: return 'Add Assignment';
      case 4: return 'Add Task';
      default: return 'Add';
    }
  }

  String _getSubtitle() {
    switch (_currentIndex) {
      case 0: return 'Manage your weekly schedule';
      case 1: return 'Track your courses';
      case 2: return 'Prepare for tests';
      case 3: return 'Complete your homework';
      case 4: return 'Stay organized';
      case 5: return 'View your statistics';
      default: return '';
    }
  }

  void _showAddDialog(BuildContext context, int index) {
    if (index == 5) return;
    try {
      switch (index) {
        case 0:
          final state = _timetableKey.currentState;
          if (state != null) state.showAddDialog(context);
          break;
        case 1:
          final screens = _screens as List<dynamic>;
          (screens[1] as dynamic).showAddDialog?.call(context);
          break;
        case 2:
          final screens = _screens as List<dynamic>;
          (screens[2] as dynamic).showAddDialog?.call(context);
          break;
        case 3:
          final screens = _screens as List<dynamic>;
          (screens[3] as dynamic).showAddDialog?.call(context);
          break;
        case 4:
          final state = _tasksKey.currentState;
          if (state != null) state.showAddEditDialog();
          break;
      }
    } catch (e) {
      debugPrint("Error showing add dialog: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}', style: GoogleFonts.poppins()),
            backgroundColor: Colors.red.shade400,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }
}
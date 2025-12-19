import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../models/task.dart';
import '../models/assignment.dart';
import '../models/quiz.dart';

class ProfileScreen extends StatefulWidget {
  final FirestoreService firestoreService;
  const ProfileScreen({super.key, required this.firestoreService});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Map<String, int> _stats = {'tasks': 0, 'assignments': 0, 'quizzes': 0, 'streak': 0};
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    try {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });

      final results = await Future.wait([
        widget.firestoreService.getTasks().first.timeout(const Duration(seconds: 10), onTimeout: () => <Task>[]),
        widget.firestoreService.getAssignments().first.timeout(const Duration(seconds: 10), onTimeout: () => <Assignment>[]),
        widget.firestoreService.getQuizzes().first.timeout(const Duration(seconds: 10), onTimeout: () => <Quiz>[]),
      ]);

      final List<Task> tasks = _safeCastList<Task>(results[0]);
      final List<Assignment> assignments = _safeCastList<Assignment>(results[1]);
      final List<Quiz> quizzes = _safeCastList<Quiz>(results[2]);

      final completedTasks = tasks.where((t) => t.isCompleted == true).length;
      final today = DateTime.now();
      final todayStart = DateTime(today.year, today.month, today.day);
      final todayEnd = todayStart.add(const Duration(days: 1));
      final todayStreak = tasks.where((t) => t.isCompleted != true || t.deadline == null ? false : (t.deadline!.isAfter(todayStart) && t.deadline!.isBefore(todayEnd))).length;

      setState(() {
        _stats = {'tasks': completedTasks, 'assignments': assignments.length, 'quizzes': quizzes.length, 'streak': todayStreak};
        _isLoading = false;
      });
    } catch (e) {
      debugPrint("Error fetching stats: $e");
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
        _stats = {'tasks': 0, 'assignments': 0, 'quizzes': 0, 'streak': 0};
      });
    }
  }

  List<T> _safeCastList<T>(dynamic data) {
    if (data == null) return <T>[];
    if (data is List<T>) return data;
    if (data is List) {
      try {
        return data.cast<T>();
      } catch (e) {
        debugPrint("Error casting list to $T: $e");
        return <T>[];
      }
    }
    return <T>[];
  }

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<AuthService>(context).currentUser;
    final String name = _getSafeName(user);
    final String email = user?.email ?? "student@example.com";
    final String avatarLetter = _getAvatarLetter(user);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0F172A) : Colors.grey.shade50,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadStats,
          color: const Color(0xFFC62828),
          backgroundColor: isDark ? const Color(0xFF1A1F3A) : Colors.white,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
            child: Column(
              children: [
                // Profile Header Card
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        const Color(0xFFC62828),
                        const Color(0xFFC62828).withOpacity(0.7),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [BoxShadow(color: const Color(0xFFC62828).withOpacity(0.2), blurRadius: 20, offset: const Offset(0, 10))],
                  ),
                  child: Column(
                    children: [
                      // Avatar
                      Container(
                        width: 90,
                        height: 90,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withOpacity(0.2),
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        child: Center(
                          child: Text(avatarLetter, style: GoogleFonts.poppins(fontSize: 44, color: Colors.white, fontWeight: FontWeight.w900)),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(name, style: GoogleFonts.poppins(fontSize: 26, fontWeight: FontWeight.w900, color: Colors.white)),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.email_outlined, color: Colors.white, size: 14),
                          const SizedBox(width: 6),
                          Text(email, style: GoogleFonts.poppins(fontSize: 12, color: Colors.white.withOpacity(0.9), fontWeight: FontWeight.w500)),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),

                // Stats Section
                _isLoading ? _buildLoadingGrid(isDark) : _errorMessage != null ? _buildErrorWidget(isDark) : _buildStatsGrid(isDark),
                const SizedBox(height: 32),

                // Info Cards
                _buildInfoCard(
                  title: "Account Status",
                  subtitle: "Active Member",
                  icon: Icons.verified_user,
                  color: Colors.green,
                  isDark: isDark,
                ),
                const SizedBox(height: 14),
                _buildInfoCard(
                  title: "Member Since",
                  subtitle: (user?.metadata.creationTime != null) ? DateFormat('MMMM yyyy').format(user!.metadata.creationTime!) : "Recently",
                  icon: Icons.calendar_today,
                  color: const Color(0xFF5C6BC0),
                  isDark: isDark,
                ),
                const SizedBox(height: 32),

                // Logout Button
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      final shouldLogout = await showDialog<bool>(
                        context: context,
                        builder: (context) => AlertDialog(
                          backgroundColor: isDark ? const Color(0xFF1A1F3A) : Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                          title: Text('Sign Out', style: GoogleFonts.poppins(fontWeight: FontWeight.w800, fontSize: 18, color: isDark ? Colors.white : Colors.black)),
                          content: Text('Are you sure you want to sign out?', style: GoogleFonts.poppins(color: isDark ? Colors.grey.shade300 : Colors.grey.shade700)),
                          actions: [
                            TextButton(onPressed: () => Navigator.pop(context, false), child: Text('Cancel', style: GoogleFonts.poppins(color: Colors.grey.shade600, fontWeight: FontWeight.w600))),
                            ElevatedButton(
                              onPressed: () => Navigator.pop(context, true),
                              style: ElevatedButton.styleFrom(backgroundColor: Colors.red.shade600),
                              child: Text('Sign Out', style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.w700)),
                            ),
                          ],
                        ),
                      );
                      if (shouldLogout == true) {
                        if (mounted) {
                          await Provider.of<AuthService>(context, listen: false).signOut();
                        }
                      }
                    },
                    icon: const Icon(Icons.logout, color: Colors.white),
                    label: Text("Sign Out", style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w800, color: Colors.white)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red.shade600,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      elevation: 4,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatsGrid(bool isDark) {
    final stats = [
      ('Tasks Done', _stats['tasks'] ?? 0, Icons.check_circle_rounded, const Color(0xFF00897B)),
      ('Assignments', _stats['assignments'] ?? 0, Icons.assignment_rounded, const Color(0xFF0097A7)),
      ('Quizzes', _stats['quizzes'] ?? 0, Icons.quiz_rounded, const Color(0xFF5C6BC0)),
      ('Today Streak', _stats['streak'] ?? 0, Icons.local_fire_department_rounded, const Color(0xFFC62828)),
    ];

    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 14,
      mainAxisSpacing: 14,
      childAspectRatio: 1.2,
      children: stats.map((stat) => _buildStatCard(stat.$1, stat.$2, stat.$3, stat.$4, isDark)).toList(),
    );
  }

  Widget _buildStatCard(String title, int count, IconData icon, Color color, bool isDark) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: isDark ? const Color(0xFF1A1F3A) : Colors.white,
        border: Border.all(color: color.withOpacity(0.2), width: 1.5),
        boxShadow: [
          BoxShadow(
              color: isDark ? Colors.black26 : color.withOpacity(0.08),
              blurRadius: 12,
              offset: const Offset(0, 4))
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {},
          child: Padding(
            padding: const EdgeInsets.all(16),
            // FIX: Wrapped Column in FittedBox to prevent overflow on smaller screens
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                        color: color.withOpacity(0.1), shape: BoxShape.circle),
                    child: Icon(icon, size: 28, color: color),
                  ),
                  const SizedBox(height: 12),
                  Text(count.toString(),
                      style: GoogleFonts.poppins(
                          fontSize: 36,
                          fontWeight: FontWeight.w900,
                          color: color)),
                  const SizedBox(height: 4),
                  Text(title,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                          fontSize: 11,
                          color: isDark
                              ? Colors.grey.shade400
                              : Colors.grey.shade600,
                          fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingGrid(bool isDark) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 14,
      mainAxisSpacing: 14,
      childAspectRatio: 1.2,
      children: List.generate(4, (index) => Container(
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), color: isDark ? const Color(0xFF1A1F3A) : Colors.grey.shade200),
        child: const Center(child: CircularProgressIndicator()),
      )),
    );
  }

  Widget _buildErrorWidget(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: isDark ? const Color(0xFF3B1010) : Colors.red.shade50, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.red.shade200, width: 1.5)),
      child: Column(
        children: [
          Icon(Icons.error_outline, size: 48, color: Colors.red.shade400),
          const SizedBox(height: 12),
          Text('Failed to load statistics', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w800, color: Colors.red.shade700)),
          const SizedBox(height: 8),
          Text('Tap refresh to try again', style: GoogleFonts.poppins(fontSize: 12, color: Colors.red.shade600)),
        ],
      ),
    );
  }

  Widget _buildInfoCard({required String title, required String subtitle, required IconData icon, required Color color, required bool isDark}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1A1F3A) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(0.2), width: 1.5),
        boxShadow: [BoxShadow(color: isDark ? Colors.black26 : color.withOpacity(0.08), blurRadius: 12, offset: const Offset(0, 4))],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: GoogleFonts.poppins(fontSize: 11, color: isDark ? Colors.grey.shade400 : Colors.grey.shade600, fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text(subtitle, style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w800, color: isDark ? Colors.white : Colors.grey.shade900)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _getSafeName(dynamic user) {
    try {
      if (user?.displayName != null && user.displayName.toString().isNotEmpty) return user.displayName.toString();
      if (user?.email != null && user.email.toString().isNotEmpty) {
        final email = user.email.toString();
        final parts = email.split('@');
        if (parts.isNotEmpty && parts[0].isNotEmpty) return parts[0];
      }
    } catch (e) {
      debugPrint("Error getting name: $e");
    }
    return "Student";
  }

  String _getAvatarLetter(dynamic user) {
    try {
      if (user?.displayName != null && user.displayName.toString().isNotEmpty) return user.displayName.toString()[0].toUpperCase();
      if (user?.email != null && user.email.toString().isNotEmpty) return user.email.toString()[0].toUpperCase();
    } catch (e) {
      debugPrint("Error getting avatar letter: $e");
    }
    return "S";
  }
}
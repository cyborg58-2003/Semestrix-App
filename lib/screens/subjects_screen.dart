import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:uuid/uuid.dart';
import 'dart:ui';
import '../models/subject.dart';
import '../services/firestore_service.dart';
import 'package:google_fonts/google_fonts.dart';

class SubjectsScreen extends StatelessWidget {
  final FirestoreService firestoreService;
  const SubjectsScreen({super.key, required this.firestoreService});

  void showAddDialog(BuildContext context, {Subject? subject}) {
    final isEdit = subject != null;
    final nameCtrl = TextEditingController(text: isEdit ? subject.name : '');
    final codeCtrl = TextEditingController(text: isEdit ? subject.code : '');
    final teacherCtrl = TextEditingController(text: isEdit ? subject.teacher : '');
    
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        backgroundColor: Colors.transparent,
        content: ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
            child: Container(
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [
                  isDark ? const Color(0xFF1A1F3A).withOpacity(0.8) : Colors.white.withOpacity(0.9), 
                  isDark ? const Color(0xFF0A0E27).withOpacity(0.5) : Colors.white.withOpacity(0.7)
                ]),
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: const Color(0xFF00FF88).withOpacity(0.2), width: 1.5),
                boxShadow: [BoxShadow(color: const Color(0xFF00FF88).withOpacity(0.1), blurRadius: 30)],
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(colors: [const Color(0xFF00FF88).withOpacity(0.3), const Color(0xFF00FF88).withOpacity(0.1)]),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFF00FF88).withOpacity(0.4), width: 1),
                          ),
                          child: Icon(isEdit ? Icons.edit : Icons.add_box, color: const Color(0xFF00FF88), size: 22),
                        ),
                        const SizedBox(width: 12),
                        ShaderMask(
                          shaderCallback: (bounds) => LinearGradient(colors: [const Color(0xFF00FF88), const Color(0xFF00D9FF)]).createShader(bounds),
                          child: Text(isEdit ? 'Edit Subject' : 'Add Subject', style: GoogleFonts.poppins(fontWeight: FontWeight.w800, fontSize: 20, color: isDark ? Colors.white : Colors.black87)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    _buildGlassyTextField(nameCtrl, 'Subject Name', Icons.book_outlined, const Color(0xFF00FF88), isDark),
                    const SizedBox(height: 14),
                    _buildGlassyTextField(codeCtrl, 'Course Code (e.g., CS101)', Icons.code, const Color(0xFF00FF88), isDark),
                    const SizedBox(height: 14),
                    _buildGlassyTextField(teacherCtrl, 'Teacher Name', Icons.person_outline, const Color(0xFF00FF88), isDark),
                  ],
                ),
              ),
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text('Cancel', style: GoogleFonts.poppins(color: Colors.grey.shade400, fontWeight: FontWeight.w600))),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [const Color(0xFF00FF88), const Color(0xFF00FF88).withOpacity(0.7)]),
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [BoxShadow(color: const Color(0xFF00FF88).withOpacity(0.5), blurRadius: 15)],
                ),
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.transparent, elevation: 0),
                  onPressed: () async {
                    final newSubject = Subject(
                      id: isEdit ? subject.id : const Uuid().v4(),
                      name: nameCtrl.text,
                      code: codeCtrl.text,
                      teacher: teacherCtrl.text,
                      color: "FF00FF88",
                      credits: 3,
                    );
                    isEdit ? await firestoreService.updateSubject(newSubject) : await firestoreService.addSubject(newSubject);
                    if (ctx.mounted) Navigator.pop(ctx);
                  },
                  child: Text(isEdit ? 'Update' : 'Add', style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.w700)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGlassyTextField(TextEditingController ctrl, String label, IconData icon, Color color, bool isDark) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: TextField(
          controller: ctrl,
          style: GoogleFonts.poppins(fontSize: 14, color: isDark ? Colors.white : Colors.black87),
          decoration: InputDecoration(
            labelText: label,
            labelStyle: GoogleFonts.poppins(color: Colors.grey.shade500, fontSize: 11),
            prefixIcon: Icon(icon, color: color),
            filled: true,
            fillColor: color.withOpacity(isDark ? 0.08 : 0.15),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: color.withOpacity(0.3), width: 1)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: color, width: 1.5)),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = Theme.of(context).scaffoldBackgroundColor;

    return Scaffold(
      backgroundColor: bgColor,
      body: StreamBuilder<List<Subject>>(
        stream: firestoreService.getSubjects(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator(color: Color(0xFF00FF88)));
          final subjects = snapshot.data!;

          if (subjects.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(30),
                    decoration: BoxDecoration(
                      gradient: RadialGradient(colors: [const Color(0xFF00FF88).withOpacity(0.15), Colors.transparent]),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.book_outlined, size: 80, color: Color(0xFF00FF88)),
                  ),
                  const SizedBox(height: 20),
                  ShaderMask(
                    shaderCallback: (bounds) => LinearGradient(colors: [const Color(0xFF00FF88), const Color(0xFF00D9FF)]).createShader(bounds),
                    child: Text("No subjects added", style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.grey.shade900)),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: subjects.length,
            itemBuilder: (context, i) {
              final s = subjects[i];
              return Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Slidable(
                  key: ValueKey(s.id),
                  endActionPane: ActionPane(
                    motion: const ScrollMotion(),
                    children: [
                      SlidableAction(onPressed: (_) => showAddDialog(context, subject: s), backgroundColor: Colors.blue, icon: Icons.edit, label: 'Edit'),
                      SlidableAction(onPressed: (_) => firestoreService.deleteSubject(s.id), backgroundColor: Colors.red, icon: Icons.delete, label: 'Delete'),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          gradient: LinearGradient(colors: [
                            isDark ? const Color(0xFF1A1F3A).withOpacity(0.6) : Colors.white,
                            isDark ? const Color(0xFF0A0E27).withOpacity(0.3) : Colors.white.withOpacity(0.9)
                          ]),
                          border: Border.all(color: const Color(0xFF00FF88).withOpacity(0.25), width: 1.5),
                          boxShadow: [BoxShadow(color: const Color(0xFF00FF88).withOpacity(0.12), blurRadius: 16, offset: const Offset(0, 8))],
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(20),
                            onTap: () => showAddDialog(context, subject: s),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Row(
                                children: [
                                  Container(
                                    width: 70,
                                    height: 70,
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(colors: [const Color(0xFF00FF88).withOpacity(0.3), const Color(0xFF00FF88).withOpacity(0.05)]),
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(color: const Color(0xFF00FF88).withOpacity(0.3), width: 1),
                                    ),
                                    child: Center(
                                      child: Container(
                                        width: 12,
                                        height: 12,
                                        decoration: BoxDecoration(color: const Color(0xFF00FF88), borderRadius: BorderRadius.circular(6)),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(s.name, style: GoogleFonts.poppins(fontWeight: FontWeight.w800, fontSize: 16, color: isDark ? Colors.white : Colors.grey.shade900)),
                                        const SizedBox(height: 6),
                                        Row(
                                          children: [
                                            Icon(Icons.code, size: 12, color: Colors.grey.shade600),
                                            const SizedBox(width: 6),
                                            Text(s.code, style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey.shade500, fontWeight: FontWeight.w600)),
                                            const SizedBox(width: 12),
                                            Icon(Icons.person, size: 12, color: Colors.grey.shade600),
                                            const SizedBox(width: 6),
                                            Expanded(child: Text(s.teacher, style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey.shade500, fontWeight: FontWeight.w600))),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(colors: [const Color(0xFF00FF88).withOpacity(0.2), const Color(0xFF00FF88).withOpacity(0.1)]),
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(color: const Color(0xFF00FF88).withOpacity(0.3), width: 1),
                                    ),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text('${s.credits}', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w800, color: const Color(0xFF00FF88))),
                                        Text('Cr', style: GoogleFonts.poppins(fontSize: 9, color: const Color(0xFF00FF88), fontWeight: FontWeight.w600)),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ),
              );
              },
            );
        },
      ),
    );
  }
}
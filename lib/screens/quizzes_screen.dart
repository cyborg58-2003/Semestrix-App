import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../models/quiz.dart';
import '../services/firestore_service.dart';
import '../services/notification_service.dart';
import 'package:google_fonts/google_fonts.dart';

class QuizzesScreen extends StatelessWidget {
  final FirestoreService firestoreService;
  const QuizzesScreen({super.key, required this.firestoreService});

  void showAddDialog(BuildContext context, {Quiz? quiz}) {
    final isEdit = quiz != null;
    final titleCtrl = TextEditingController(text: isEdit ? quiz.title : '');
    final subjectCtrl = TextEditingController(text: isEdit ? quiz.subject : '');
    final descCtrl = TextEditingController(text: isEdit ? quiz.description : '');
    DateTime? deadline = isEdit ? quiz.deadline : null;
    TimeOfDay? quizTime = isEdit ? TimeOfDay(hour: quiz.deadline.hour, minute: quiz.deadline.minute) : null;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        backgroundColor: isDark ? const Color(0xFF1A1F3A) : Colors.white,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: const Color(0xFF5C6BC0).withOpacity(0.15), borderRadius: BorderRadius.circular(12)),
              child: const Icon(Icons.quiz, color: Color(0xFF5C6BC0), size: 22),
            ),
            const SizedBox(width: 12),
            Text(isEdit ? 'Edit Quiz' : 'New Quiz', style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 18, color: isDark ? Colors.white : Colors.grey.shade900)),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildTextField(titleCtrl, 'Quiz Title', Icons.quiz, isDark),
              const SizedBox(height: 14),
              _buildTextField(subjectCtrl, 'Subject', Icons.subject, isDark),
              const SizedBox(height: 14),
              _buildTextField(descCtrl, 'Topics/Details', Icons.description, isDark, maxLines: 3),
              const SizedBox(height: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Quiz Date', style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w700, color: isDark ? Colors.grey.shade300 : Colors.grey.shade700)),
                  const SizedBox(height: 6),
                  InkWell(
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: ctx,
                        initialDate: deadline ?? DateTime.now().add(const Duration(days: 3)),
                        firstDate: DateTime.now(),
                        lastDate: DateTime(2030),
                        builder: (context, child) {
                          return Theme(
                            data: isDark ? ThemeData.dark().copyWith(
                              colorScheme: const ColorScheme.dark(primary: Color(0xFF5C6BC0), onPrimary: Colors.white, surface: Color(0xFF1A1F3A), onSurface: Colors.white),
                              dialogBackgroundColor: const Color(0xFF1A1F3A),
                            ) : Theme.of(context),
                            child: child!,
                          );
                        },
                      );
                      if (picked != null) deadline = picked;
                    },
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                          border: Border.all(color: isDark ? Colors.grey.shade700 : Colors.grey.shade300),
                          borderRadius: BorderRadius.circular(10)
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.calendar_today, size: 16, color: Color(0xFF5C6BC0)),
                          const SizedBox(width: 8),
                          Text(deadline != null ? DateFormat('EEEE, MMM dd').format(deadline!) : 'Select date', style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 13, color: deadline != null ? (isDark ? Colors.white : Colors.grey.shade900) : Colors.grey.shade500)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Quiz Time', style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w700, color: isDark ? Colors.grey.shade300 : Colors.grey.shade700)),
                  const SizedBox(height: 6),
                  InkWell(
                    onTap: () async {
                      final picked = await showTimePicker(
                        context: ctx,
                        initialTime: quizTime ?? TimeOfDay.now(),
                        builder: (context, child) {
                          return Theme(
                            data: isDark ? ThemeData.dark().copyWith(
                              colorScheme: const ColorScheme.dark(primary: Color(0xFF5C6BC0), onPrimary: Colors.white, surface: Color(0xFF1A1F3A), onSurface: Colors.white),
                              timePickerTheme: TimePickerThemeData(backgroundColor: const Color(0xFF1A1F3A), dialBackgroundColor: Colors.grey.shade800),
                            ) : Theme.of(context),
                            child: child!,
                          );
                        },
                      );
                      if (picked != null) quizTime = picked;
                    },
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                          border: Border.all(color: isDark ? Colors.grey.shade700 : Colors.grey.shade300),
                          borderRadius: BorderRadius.circular(10)
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.access_time, size: 16, color: Color(0xFF5C6BC0)),
                          const SizedBox(width: 8),
                          Text(quizTime?.format(ctx) ?? 'Select time', style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 13, color: quizTime != null ? (isDark ? Colors.white : Colors.grey.shade900) : Colors.grey.shade500)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text('Cancel', style: GoogleFonts.poppins(color: Colors.grey.shade600, fontWeight: FontWeight.w600))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF5C6BC0),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () async {
              if (titleCtrl.text.trim().isEmpty || subjectCtrl.text.trim().isEmpty || deadline == null || quizTime == null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Please fill all fields', style: GoogleFonts.poppins()),
                    backgroundColor: Colors.red.shade400,
                    behavior: SnackBarBehavior.floating,
                  ),
                );
                return;
              }

              final finalDeadline = DateTime(deadline!.year, deadline!.month, deadline!.day, quizTime!.hour, quizTime!.minute);
              final newQuiz = Quiz(
                id: isEdit ? quiz.id : const Uuid().v4(),
                title: titleCtrl.text.trim(),
                subject: subjectCtrl.text.trim(),
                description: descCtrl.text.trim(),
                deadline: finalDeadline,
              );

              if (isEdit) {
                await firestoreService.updateQuiz(newQuiz);
              } else {
                await firestoreService.addQuiz(newQuiz);
              }

              NotificationService.scheduleDeadlineNotification(
                id: newQuiz.id,
                title: "Quiz Reminder!",
                body: "Your quiz '${newQuiz.title}' is starting!",
                deadline: finalDeadline,
              ).catchError((e) => debugPrint('Notification error: $e'));

              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: Text(isEdit ? 'Update' : 'Add', style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField(TextEditingController ctrl, String label, IconData icon, bool isDark, {int maxLines = 1}) {
    return TextField(
      controller: ctrl,
      maxLines: maxLines,
      style: GoogleFonts.poppins(fontSize: 14, color: isDark ? Colors.white : Colors.grey.shade900),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: GoogleFonts.poppins(color: isDark ? Colors.grey.shade400 : Colors.grey.shade600, fontSize: 12),
        prefixIcon: Icon(icon, color: const Color(0xFF5C6BC0)),
        filled: true,
        fillColor: isDark ? Colors.black12 : Colors.transparent,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: isDark ? Colors.grey.shade700 : Colors.grey.shade300)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: isDark ? Colors.grey.shade700 : Colors.grey.shade300)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFF5C6BC0), width: 2)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = Theme.of(context).scaffoldBackgroundColor;

    return Scaffold(
      backgroundColor: bgColor,
      body: StreamBuilder<List<Quiz>>(
        stream: firestoreService.getQuizzes(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator(color: Color(0xFF5C6BC0)));
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 80, color: Colors.red.shade300),
                  const SizedBox(height: 16),
                  Text("Error loading quizzes", style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black)),
                ],
              ),
            );
          }

          final quizzes = snapshot.data ?? [];
          if (quizzes.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(padding: const EdgeInsets.all(30), decoration: BoxDecoration(color: const Color(0xFF5C6BC0).withOpacity(0.1), borderRadius: BorderRadius.circular(30)), child: const Icon(Icons.quiz, size: 80, color: Color(0xFF5C6BC0))),
                  const SizedBox(height: 20),
                  Text("No quizzes yet!", style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.grey.shade900)),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: quizzes.length,
            itemBuilder: (context, i) {
              final q = quizzes[i];
              final isCompleted = q.isCompleted;

              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Slidable(
                  key: ValueKey(q.id),
                  endActionPane: ActionPane(motion: const ScrollMotion(), children: [
                    SlidableAction(onPressed: (_) => showAddDialog(context, quiz: q), backgroundColor: Colors.blue.shade400, icon: Icons.edit, label: 'Edit', borderRadius: const BorderRadius.horizontal(left: Radius.circular(14))),
                    SlidableAction(onPressed: (_) => firestoreService.deleteQuiz(q.id), backgroundColor: Colors.red.shade400, icon: Icons.delete, label: 'Delete', borderRadius: const BorderRadius.horizontal(right: Radius.circular(14))),
                  ]),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      color: isDark ? const Color(0xFF1A1F3A) : Colors.white,
                      border: Border.all(color: (isCompleted ? Colors.green : const Color(0xFF5C6BC0)).withOpacity(0.2), width: 1.5),
                      boxShadow: [BoxShadow(color: isDark ? Colors.black26 : const Color(0xFF5C6BC0).withOpacity(0.08), blurRadius: 10, offset: const Offset(0, 3))],
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () async {
                          final updatedQuiz = Quiz(
                            id: q.id,
                            title: q.title,
                            subject: q.subject,
                            description: q.description,
                            deadline: q.deadline,
                            isCompleted: !q.isCompleted,
                          );
                          await firestoreService.updateQuiz(updatedQuiz);
                        },
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(14),
                          leading: Container(
                            width: 50,
                            height: 50,
                            decoration: BoxDecoration(color: (isCompleted ? Colors.green : const Color(0xFF5C6BC0)).withOpacity(0.15), borderRadius: BorderRadius.circular(12)),
                            child: Icon(isCompleted ? Icons.check_circle : Icons.quiz, color: isCompleted ? Colors.green : const Color(0xFF5C6BC0), size: 24),
                          ),
                          title: Text(
                            q.title,
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                              color: isCompleted ? Colors.grey.shade500 : (isDark ? Colors.white : Colors.grey.shade900),
                              decoration: isCompleted ? TextDecoration.lineThrough : null,
                            ),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Icon(Icons.subject, size: 13, color: isDark ? Colors.grey.shade400 : Colors.grey.shade500),
                                  const SizedBox(width: 4),

                                  // ✅ FIXED HERE
                                  Expanded(
                                    child: Text(
                                      q.subject,
                                      style: GoogleFonts.poppins(
                                        fontSize: 12,
                                        color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                                        fontWeight: FontWeight.w500,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),

                                  const SizedBox(width: 12),
                                  Icon(Icons.calendar_today, size: 13, color: isDark ? Colors.grey.shade400 : Colors.grey.shade500),
                                  const SizedBox(width: 4),
                                  Text(DateFormat('MMM dd, hh:mm a').format(q.deadline), style: GoogleFonts.poppins(fontSize: 12, color: isDark ? Colors.grey.shade400 : Colors.grey.shade600, fontWeight: FontWeight.w500)),
                                ],
                              ),
                            ],
                          ),
                          trailing: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(color: (isCompleted ? Colors.green : const Color(0xFF5C6BC0)).withOpacity(0.15), borderRadius: BorderRadius.circular(8)),
                            child: Text(isCompleted ? 'Done' : 'Pending', style: GoogleFonts.poppins(fontSize: 10, fontWeight: FontWeight.w800, color: isCompleted ? Colors.green : const Color(0xFF5C6BC0))),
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

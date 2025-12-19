import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../models/assignment.dart';
import '../services/firestore_service.dart';
import '../services/notification_service.dart';
import 'package:google_fonts/google_fonts.dart';

class AssignmentsScreen extends StatelessWidget {
  final FirestoreService firestoreService;
  const AssignmentsScreen({super.key, required this.firestoreService});

  void showAddDialog(BuildContext context, {Assignment? assignment}) {
    final isEdit = assignment != null;
    final titleCtrl = TextEditingController(text: isEdit ? assignment.title : '');
    final subjectCtrl = TextEditingController(text: isEdit ? assignment.subject : '');
    final descCtrl = TextEditingController(text: isEdit ? assignment.description : '');
    DateTime? deadline = isEdit ? assignment.deadline : null;
    TimeOfDay? dueTime = isEdit ? TimeOfDay(hour: assignment.deadline.hour, minute: assignment.deadline.minute) : null;
    String priority = isEdit ? assignment.priority : 'medium';

    // Check theme for dialog
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dialogBgColor = isDark ? const Color(0xFF1A1F3A) : Colors.white;
    final textColor = isDark ? Colors.white : Colors.grey.shade900;
    final labelColor = isDark ? Colors.grey.shade400 : Colors.grey.shade700;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        backgroundColor: dialogBgColor,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFF0097A7).withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.assignment_outlined, color: Color(0xFF0097A7), size: 22),
            ),
            const SizedBox(width: 12),
            // FIX: Wrapped in Flexible/FittedBox to prevent text wrapping
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  isEdit ? 'Edit Assignment' : 'New Assignment',
                  style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w700, fontSize: 18, color: textColor),
                ),
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildTextField(titleCtrl, 'Title', Icons.title, isDark),
              const SizedBox(height: 14),
              _buildTextField(subjectCtrl, 'Subject', Icons.subject, isDark),
              const SizedBox(height: 14),
              _buildTextField(descCtrl, 'Description', Icons.description, isDark, maxLines: 3),
              const SizedBox(height: 16),
              // Date Picker
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Due Date', style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w700, color: labelColor)),
                  const SizedBox(height: 6),
                  InkWell(
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: ctx,
                        initialDate: deadline ?? DateTime.now(),
                        firstDate: DateTime.now(),
                        lastDate: DateTime(2030),
                        builder: (context, child) {
                          return Theme(
                            data: isDark ? _darkDateTheme(context) : Theme.of(context),
                            child: child!,
                          );
                        },
                      );
                      if (picked != null) deadline = picked;
                    },
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        border: Border.all(color: isDark ? Colors.white24 : Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.calendar_today, size: 16, color: const Color(0xFF0097A7)),
                          const SizedBox(width: 8),
                          Text(
                            deadline != null ? DateFormat('MMM dd, yyyy').format(deadline!) : 'Select date',
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                              color: deadline != null ? textColor : (isDark ? Colors.white38 : Colors.grey.shade500),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              // Time Picker
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Due Time', style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w700, color: labelColor)),
                  const SizedBox(height: 6),
                  InkWell(
                    onTap: () async {
                      final picked = await showTimePicker(
                          context: ctx,
                          initialTime: dueTime ?? TimeOfDay.now(),
                          builder: (context, child) {
                            return Theme(
                              data: isDark ? _darkDateTheme(context) : Theme.of(context),
                              child: child!,
                            );
                          });
                      if (picked != null) dueTime = picked;
                    },
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        border: Border.all(color: isDark ? Colors.white24 : Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.access_time, size: 16, color: const Color(0xFF0097A7)),
                          const SizedBox(width: 8),
                          Text(
                            dueTime?.format(ctx) ?? 'Select time',
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                              color: dueTime != null ? textColor : (isDark ? Colors.white38 : Colors.grey.shade500),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // Priority Dropdown
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Priority', style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w700, color: labelColor)),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    initialValue: priority,
                    dropdownColor: dialogBgColor,
                    items: ['low', 'medium', 'high']
                        .map((e) => DropdownMenuItem(
                        value: e,
                        child: Row(children: [
                          Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(color: _getPriorityColor(e), shape: BoxShape.circle)),
                          const SizedBox(width: 8),
                          Text(e.toUpperCase(), style: GoogleFonts.poppins(color: textColor))
                        ])))
                        .toList(),
                    onChanged: (v) => priority = v!,
                    decoration: InputDecoration(
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: isDark ? Colors.white24 : Colors.grey.shade300)),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: isDark ? Colors.white24 : Colors.grey.shade300)),
                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFF0097A7), width: 2)),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text('Cancel',
                  style: GoogleFonts.poppins(
                      color: isDark ? Colors.grey.shade400 : Colors.grey.shade600, fontWeight: FontWeight.w600))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0097A7),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () async {
              if (titleCtrl.text.trim().isEmpty || subjectCtrl.text.trim().isEmpty || deadline == null || dueTime == null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Please fill all fields', style: GoogleFonts.poppins()),
                    backgroundColor: Colors.red.shade400,
                    behavior: SnackBarBehavior.floating,
                  ),
                );
                return;
              }

              final finalDeadline = DateTime(deadline!.year, deadline!.month, deadline!.day, dueTime!.hour, dueTime!.minute);
              final newAssignment = Assignment(
                id: isEdit ? assignment.id : const Uuid().v4(),
                title: titleCtrl.text.trim(),
                subject: subjectCtrl.text.trim(),
                description: descCtrl.text.trim(),
                deadline: finalDeadline,
                priority: priority,
              );

              if (isEdit) {
                await firestoreService.updateAssignment(newAssignment);
              } else {
                await firestoreService.addAssignment(newAssignment);
              }

              NotificationService.scheduleDeadlineNotification(
                id: newAssignment.id,
                title: "Assignment Due Soon!",
                body: "'${newAssignment.title}' is due!",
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
        prefixIcon: Icon(icon, color: const Color(0xFF0097A7)),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: isDark ? Colors.white24 : Colors.grey.shade300)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: isDark ? Colors.white24 : Colors.grey.shade300)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFF0097A7), width: 2)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      ),
    );
  }

  ThemeData _darkDateTheme(BuildContext context) {
    return Theme.of(context).copyWith(
      colorScheme: const ColorScheme.dark(
        primary: Color(0xFF0097A7),
        onPrimary: Colors.white,
        surface: Color(0xFF1A1F3A),
        onSurface: Colors.white,
      ),
      dialogBackgroundColor: const Color(0xFF1A1F3A),
    );
  }

  Color _getPriorityColor(String priority) {
    switch (priority) {
      case 'high': return Colors.red;
      case 'medium': return Colors.orange;
      default: return Colors.green;
    }
  }

  @override
  Widget build(BuildContext context) {
    // 1. Determine theme brightness
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // 2. Define theme colors
    final bgColor = isDark ? const Color(0xFF0F172A) : Colors.grey.shade50;
    final cardColor = isDark ? const Color(0xFF1A1F3A) : Colors.white;
    final titleColor = isDark ? Colors.white : Colors.grey.shade900;
    final subtitleColor = isDark ? Colors.grey.shade400 : Colors.grey.shade600;

    return Scaffold(
      backgroundColor: bgColor,
      body: StreamBuilder<List<Assignment>>(
        stream: firestoreService.getAssignments(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator(color: Color(0xFF0097A7)));
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 80, color: Colors.red.shade300),
                  const SizedBox(height: 16),
                  Text("Error loading assignments", style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold, color: titleColor)),
                ],
              ),
            );
          }

          final assignments = snapshot.data ?? [];
          if (assignments.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                      padding: const EdgeInsets.all(30),
                      decoration: BoxDecoration(
                          color: const Color(0xFF0097A7).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(30)
                      ),
                      child: const Icon(Icons.assignment_outlined, size: 80, color: Color(0xFF0097A7))
                  ),
                  const SizedBox(height: 20),
                  Text("No assignments yet!", style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.bold, color: titleColor)),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: assignments.length,
            itemBuilder: (context, i) {
              final a = assignments[i];
              final color = a.priority == 'high' ? Colors.red : a.priority == 'medium' ? Colors.orange : Colors.green;
              final isOverdue = a.deadline.isBefore(DateTime.now());

              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Slidable(
                  key: ValueKey(a.id),
                  endActionPane: ActionPane(motion: const ScrollMotion(), children: [
                    SlidableAction(onPressed: (_) => showAddDialog(context, assignment: a), backgroundColor: Colors.blue.shade400, icon: Icons.edit, label: 'Edit'),
                    SlidableAction(onPressed: (_) => firestoreService.deleteAssignment(a.id), backgroundColor: Colors.red.shade400, icon: Icons.delete, label: 'Delete'),
                  ]),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      color: cardColor,
                      border: Border.all(color: (isOverdue ? Colors.red : color).withOpacity(0.2), width: 1.5),
                      boxShadow: [BoxShadow(color: isDark ? Colors.black26 : color.withOpacity(0.08), blurRadius: 10, offset: const Offset(0, 3))],
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(14),
                      leading: Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(color: color.withOpacity(0.15), borderRadius: BorderRadius.circular(12)),
                        child: Icon(Icons.assignment_rounded, color: color, size: 24),
                      ),
                      title: Text(a.title, style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 15, color: titleColor)),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 4),
                          // FIX: Used Flexible/Expanded to prevent overflow in Row
                          Row(
                            children: [
                              Icon(Icons.subject, size: 13, color: Colors.grey.shade500),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                    a.subject,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.poppins(fontSize: 12, color: subtitleColor, fontWeight: FontWeight.w500)
                                ),
                              ),
                              const SizedBox(width: 12),
                              Icon(Icons.calendar_today, size: 13, color: Colors.grey.shade500),
                              const SizedBox(width: 4),
                              Text(
                                  DateFormat('MMM dd, hh:mm a').format(a.deadline),
                                  style: GoogleFonts.poppins(fontSize: 12, color: subtitleColor, fontWeight: FontWeight.w500)
                              ),
                            ],
                          ),
                        ],
                      ),
                      trailing: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(color: (isOverdue ? Colors.red : color).withOpacity(0.15), borderRadius: BorderRadius.circular(8)),
                        child: Text(a.priority.toUpperCase(), style: GoogleFonts.poppins(fontSize: 10, fontWeight: FontWeight.w800, color: isOverdue ? Colors.red : color)),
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
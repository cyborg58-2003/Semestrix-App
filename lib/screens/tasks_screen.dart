import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import 'package:confetti/confetti.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:ui';
import '../models/task.dart';
import '../services/firestore_service.dart';

class TasksScreen extends StatefulWidget {
  final FirestoreService firestoreService;
  const TasksScreen({super.key, required this.firestoreService});

  @override
  TasksScreenState createState() => TasksScreenState();
}

class TasksScreenState extends State<TasksScreen> with SingleTickerProviderStateMixin {
  late final ConfettiController _confettiController;
  late TabController _tabController;
  String _selectedFilter = 'all';

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: const Duration(seconds: 2));
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _confettiController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  Color _getCategoryColor(String category) {
    switch (category) {
      case 'personal': return const Color(0xFF8338EC);
      case 'study': return const Color(0xFF00FF88);
      case 'health': return const Color(0xFFFF006E);
      case 'other': return const Color(0xFF00D9FF);
      default: return Colors.grey;
    }
  }

  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'personal': return Icons.person;
      case 'study': return Icons.school;
      case 'health': return Icons.favorite;
      case 'other': return Icons.more_horiz;
      default: return Icons.category;
    }
  }

  void showAddEditDialog({Task? task}) {
    final isEdit = task != null;
    final titleCtrl = TextEditingController(text: isEdit ? task.title : '');
    final descCtrl = TextEditingController(text: isEdit ? task.description : '');
    DateTime? selectedDate = isEdit ? task.deadline : null;
    String selectedCategory = isEdit ? task.category : 'personal';
    bool isLoading = false;
    
    // Dialog always uses dark theme for the specific glassy look, or we can adapt it.
    // Let's adapt it slightly but keep the glassy feel.
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dialogBg = isDark ? const Color(0xFF0A0E27) : Colors.white;
    final textColor = isDark ? Colors.white : Colors.grey.shade900;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => StatefulBuilder(
        builder: (dialogContext, setStateDialog) => AlertDialog(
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
                  border: Border.all(color: _getCategoryColor(selectedCategory).withOpacity(0.2), width: 1.5),
                  boxShadow: [BoxShadow(color: _getCategoryColor(selectedCategory).withOpacity(0.1), blurRadius: 30)],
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
                              gradient: LinearGradient(colors: [_getCategoryColor(selectedCategory).withOpacity(0.3), _getCategoryColor(selectedCategory).withOpacity(0.1)]),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: _getCategoryColor(selectedCategory).withOpacity(0.4), width: 1),
                            ),
                            child: Icon(isEdit ? Icons.edit : Icons.add_task, color: _getCategoryColor(selectedCategory), size: 22),
                          ),
                          const SizedBox(width: 12),
                          ShaderMask(
                            shaderCallback: (bounds) => LinearGradient(colors: [_getCategoryColor(selectedCategory), _getCategoryColor(selectedCategory).withOpacity(0.6)]).createShader(bounds),
                            child: Text(isEdit ? 'Edit Task' : 'Create Task', style: GoogleFonts.poppins(fontWeight: FontWeight.w800, fontSize: 20, color: textColor)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      _buildGlassyTextField(titleCtrl, 'Task Title', Icons.title, _getCategoryColor(selectedCategory), isDark),
                      const SizedBox(height: 14),
                      _buildGlassyTextField(descCtrl, 'Description (optional)', Icons.description, _getCategoryColor(selectedCategory), isDark, maxLines: 3),
                      const SizedBox(height: 16),
                      Text('Category', style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.grey.shade600)),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: ['personal', 'study', 'health', 'other'].map((category) {
                          final isSelected = selectedCategory == category;
                          return FilterChip(
                            selected: isSelected,
                            label: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(_getCategoryIcon(category), size: 14, color: isSelected ? Colors.white : _getCategoryColor(category)),
                                const SizedBox(width: 6),
                                Text(category[0].toUpperCase() + category.substring(1), style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w700, color: isSelected ? Colors.white : (isDark ? Colors.white : Colors.black87))),
                              ],
                            ),
                            onSelected: (selected) {
                              if (selected) setStateDialog(() => selectedCategory = category);
                            },
                            selectedColor: _getCategoryColor(category),
                            checkmarkColor: Colors.white,
                            backgroundColor: _getCategoryColor(category).withOpacity(0.1),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: isSelected ? _getCategoryColor(category) : Colors.transparent, width: 1.5)),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 16),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                          child: InkWell(
                            onTap: () async {
                              final picked = await showDatePicker(
                                context: dialogContext,
                                initialDate: selectedDate ?? DateTime.now(),
                                firstDate: DateTime.now(),
                                lastDate: DateTime(2035),
                              );
                              if (picked != null) setStateDialog(() => selectedDate = picked);
                            },
                            child: Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(colors: [_getCategoryColor(selectedCategory).withOpacity(0.1), _getCategoryColor(selectedCategory).withOpacity(0.05)]),
                                border: Border.all(color: _getCategoryColor(selectedCategory).withOpacity(0.3), width: 1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                children: [
                                  Icon(Icons.calendar_today, color: _getCategoryColor(selectedCategory), size: 18),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text('Deadline', style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey.shade600, fontWeight: FontWeight.w500)),
                                        Text(
                                          selectedDate != null ? DateFormat('EEEE, MMM dd').format(selectedDate!) : "No deadline",
                                          style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w700, color: textColor),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (selectedDate != null)
                                    IconButton(icon: const Icon(Icons.clear, size: 18, color: Colors.grey), onPressed: () => setStateDialog(() => selectedDate = null)),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: isLoading ? null : () => Navigator.pop(dialogContext),
              child: Text('Cancel', style: GoogleFonts.poppins(color: Colors.grey.shade400, fontWeight: FontWeight.w600)),
            ),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [_getCategoryColor(selectedCategory), _getCategoryColor(selectedCategory).withOpacity(0.7)]),
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: [BoxShadow(color: _getCategoryColor(selectedCategory).withOpacity(0.5), blurRadius: 15)],
                  ),
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.transparent, elevation: 0),
                    onPressed: isLoading
                        ? null
                        : () async {
                            if (titleCtrl.text.trim().isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Please enter a task title', style: GoogleFonts.poppins()),
                                  backgroundColor: const Color(0xFFFF006E),
                                  behavior: SnackBarBehavior.floating,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                ),
                              );
                              return;
                            }

                            setStateDialog(() => isLoading = true);

                            final newTask = Task(
                              id: isEdit ? task.id : const Uuid().v4(),
                              title: titleCtrl.text.trim(),
                              description: descCtrl.text.trim(),
                              deadline: selectedDate,
                              category: selectedCategory,
                              isCompleted: isEdit ? task.isCompleted : false,
                            );

                            try {
                              if (isEdit) {
                                await widget.firestoreService.updateTask(newTask);
                              } else {
                                await widget.firestoreService.addTask(newTask);
                              }

                              if (context.mounted) Navigator.pop(dialogContext);
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Row(children: [const Icon(Icons.check_circle, color: Colors.white), const SizedBox(width: 12), Text(isEdit ? 'Task updated!' : 'Task added!', style: GoogleFonts.poppins())]),
                                    backgroundColor: const Color(0xFF00FF88),
                                    behavior: SnackBarBehavior.floating,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  ),
                                );
                              }
                            } catch (e) {
                              setStateDialog(() => isLoading = false);
                              if (mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('Error: $e', style: GoogleFonts.poppins()),
                                    backgroundColor: const Color(0xFFFF006E),
                                    behavior: SnackBarBehavior.floating,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  ),
                                );
                              }
                            }
                          },
                    child: isLoading
                        ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                        : Text(isEdit ? 'Update Task' : 'Add Task', style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.w700)),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGlassyTextField(TextEditingController ctrl, String label, IconData icon, Color color, bool isDark, {int maxLines = 1}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: TextField(
          controller: ctrl,
          maxLines: maxLines,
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

  List<Task> _filterTasks(List<Task> tasks) {
    switch (_selectedFilter) {
      case 'active': return tasks.where((t) => !t.isCompleted).toList();
      case 'completed': return tasks.where((t) => t.isCompleted).toList();
      default: return tasks;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = Theme.of(context).scaffoldBackgroundColor;

    return Scaffold(
      backgroundColor: bgColor,
      body: Column(
        children: [
          // Tab Filter
          ClipRRect(
            borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(20), bottomRight: Radius.circular(20)),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Container(
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF1A1F3A).withOpacity(0.4) : Colors.white.withOpacity(0.8),
                  border: Border(bottom: BorderSide(color: const Color(0xFF8338EC).withOpacity(0.2), width: 1)),
                  borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(20), bottomRight: Radius.circular(20)),
                ),
                child: TabBar(
                  controller: _tabController,
                  indicatorColor: const Color(0xFF8338EC),
                  indicatorWeight: 3,
                  labelColor: const Color(0xFF8338EC),
                  unselectedLabelColor: Colors.grey.shade600,
                  labelStyle: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w700),
                  unselectedLabelStyle: GoogleFonts.poppins(fontSize: 12),
                  onTap: (index) {
                    setState(() {
                      _selectedFilter = ['all', 'active', 'completed'][index];
                    });
                  },
                  tabs: const [
                    Tab(text: 'All Tasks'),
                    Tab(text: 'Active'),
                    Tab(text: 'Completed'),
                  ],
                ),
              ),
            ),
          ),

          // Tasks List
          Expanded(
            child: Stack(
              children: [
                StreamBuilder<List<Task>>(
                  stream: widget.firestoreService.getTasks(),
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.error_outline, size: 80, color: const Color(0xFFFF006E)),
                            const SizedBox(height: 16),
                            Text("Error loading tasks", style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.grey.shade900)),
                          ],
                        ),
                      );
                    }

                    if (!snapshot.hasData) return const Center(child: CircularProgressIndicator(color: Color(0xFF8338EC)));

                    final allTasks = snapshot.data!;
                    final filteredTasks = _filterTasks(allTasks);

                    if (filteredTasks.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(30),
                              decoration: BoxDecoration(
                                gradient: RadialGradient(colors: [const Color(0xFF8338EC).withOpacity(0.15), Colors.transparent]),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                _selectedFilter == 'completed' ? Icons.task_alt : Icons.celebration,
                                size: 80,
                                color: const Color(0xFF8338EC).withOpacity(0.5),
                              ),
                            ),
                            const SizedBox(height: 20),
                            ShaderMask(
                              shaderCallback: (bounds) => LinearGradient(colors: [const Color(0xFF8338EC), const Color(0xFF00D9FF)]).createShader(bounds),
                              child: Text(
                                _selectedFilter == 'completed'
                                    ? "No completed tasks yet"
                                    : _selectedFilter == 'active'
                                        ? "No active tasks"
                                        : "No tasks yet!",
                                textAlign: TextAlign.center,
                                style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.grey.shade900),
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    return ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                      itemCount: filteredTasks.length,
                      itemBuilder: (context, index) {
                        final task = filteredTasks[index];
                        final categoryColor = _getCategoryColor(task.category);
                        final isOverdue = task.deadline != null && task.deadline!.isBefore(DateTime.now()) && !task.isCompleted;

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 14),
                          child: Slidable(
                            key: ValueKey(task.id),
                            endActionPane: ActionPane(
                              motion: const StretchMotion(),
                              extentRatio: 0.4,
                              children: [
                                SlidableAction(
                                  onPressed: (_) => showAddEditDialog(task: task),
                                  backgroundColor: Colors.blue.shade400,
                                  foregroundColor: Colors.white,
                                  icon: Icons.edit,
                                  label: 'Edit',
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                SlidableAction(
                                  onPressed: (_) async {
                                    await widget.firestoreService.deleteTask(task.id);
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(content: Row(children: [const Icon(Icons.delete, color: Colors.white), const SizedBox(width: 12), Text('Task deleted', style: GoogleFonts.poppins())]), backgroundColor: Colors.red.shade400, behavior: SnackBarBehavior.floating, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                                      );
                                    }
                                  },
                                  backgroundColor: Colors.red.shade400,
                                  foregroundColor: Colors.white,
                                  icon: Icons.delete,
                                  label: 'Delete',
                                  borderRadius: BorderRadius.circular(20),
                                ),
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
                                    border: Border.all(color: (task.isCompleted ? const Color(0xFF00FF88) : isOverdue ? const Color(0xFFFF006E) : categoryColor).withOpacity(0.25), width: 1.5),
                                    boxShadow: [BoxShadow(color: categoryColor.withOpacity(0.12), blurRadius: 16, offset: const Offset(0, 8))],
                                  ),
                                  child: Material(
                                    color: Colors.transparent,
                                    child: InkWell(
                                      borderRadius: BorderRadius.circular(20),
                                      onTap: () => showAddEditDialog(task: task),
                                      child: Padding(
                                        padding: const EdgeInsets.all(16),
                                        child: Row(
                                          children: [
                                            GestureDetector(
                                              onTap: () async {
                                                final updated = Task(
                                                  id: task.id,
                                                  title: task.title,
                                                  description: task.description,
                                                  deadline: task.deadline,
                                                  category: task.category,
                                                  isCompleted: !task.isCompleted,
                                                );
                                                await widget.firestoreService.updateTask(updated);
                                                if (!task.isCompleted) {
                                                  _confettiController.play();
                                                }
                                              },
                                              child: Container(
                                                width: 32,
                                                height: 32,
                                                decoration: BoxDecoration(
                                                  shape: BoxShape.circle,
                                                  gradient: task.isCompleted ? LinearGradient(colors: [const Color(0xFF00FF88), const Color(0xFF00FF88).withOpacity(0.6)]) : null,
                                                  border: Border.all(color: task.isCompleted ? const Color(0xFF00FF88) : Colors.grey.shade600, width: 2.5),
                                                ),
                                                child: task.isCompleted ? const Icon(Icons.check, size: 16, color: Colors.white) : null,
                                              ),
                                            ),
                                            const SizedBox(width: 16),

                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    task.title,
                                                    style: GoogleFonts.poppins(
                                                      fontSize: 15,
                                                      fontWeight: FontWeight.w700,
                                                      decoration: task.isCompleted ? TextDecoration.lineThrough : null,
                                                      color: task.isCompleted ? Colors.grey.shade500 : (isDark ? Colors.white : Colors.grey.shade900),
                                                    ),
                                                  ),
                                                  if (task.description.isNotEmpty) ...[
                                                    const SizedBox(height: 4),
                                                    Text(task.description, style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey.shade600), maxLines: 2, overflow: TextOverflow.ellipsis),
                                                  ],
                                                  const SizedBox(height: 8),
                                                  Row(
                                                    children: [
                                                      Container(
                                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                                        decoration: BoxDecoration(
                                                          gradient: LinearGradient(colors: [categoryColor.withOpacity(0.2), categoryColor.withOpacity(0.1)]),
                                                          borderRadius: BorderRadius.circular(8),
                                                          border: Border.all(color: categoryColor.withOpacity(0.3), width: 1),
                                                        ),
                                                        child: Row(
                                                          mainAxisSize: MainAxisSize.min,
                                                          children: [
                                                            Icon(_getCategoryIcon(task.category), size: 10, color: categoryColor),
                                                            const SizedBox(width: 4),
                                                            Text(task.category[0].toUpperCase() + task.category.substring(1), style: GoogleFonts.poppins(fontSize: 9, fontWeight: FontWeight.w700, color: categoryColor)),
                                                          ],
                                                        ),
                                                      ),
                                                      if (task.deadline != null) ...[
                                                        const SizedBox(width: 8),
                                                        Container(
                                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                                          decoration: BoxDecoration(
                                                            gradient: LinearGradient(
                                                              colors: [
                                                                (isOverdue ? const Color(0xFFFF006E) : Colors.grey.shade700).withOpacity(0.2),
                                                                (isOverdue ? const Color(0xFFFF006E) : Colors.grey.shade700).withOpacity(0.1),
                                                              ],
                                                            ),
                                                            borderRadius: BorderRadius.circular(8),
                                                            border: Border.all(color: (isOverdue ? const Color(0xFFFF006E) : Colors.grey.shade700).withOpacity(0.3), width: 1),
                                                          ),
                                                          child: Row(
                                                            mainAxisSize: MainAxisSize.min,
                                                            children: [
                                                              Icon(Icons.calendar_today, size: 10, color: isOverdue ? const Color(0xFFFF006E) : Colors.grey.shade600),
                                                              const SizedBox(width: 4),
                                                              Text(DateFormat('MMM dd').format(task.deadline!), style: GoogleFonts.poppins(fontSize: 9, fontWeight: FontWeight.w700, color: isOverdue ? const Color(0xFFFF006E) : Colors.grey.shade600)),
                                                            ],
                                                          ),
                                                        ),
                                                      ],
                                                    ],
                                                  ),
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
                Align(
                  alignment: Alignment.topCenter,
                  child: ConfettiWidget(
                    confettiController: _confettiController,
                    blastDirectionality: BlastDirectionality.explosive,
                    shouldLoop: false,
                    colors: const [Color(0xFF8338EC), Color(0xFF00D9FF), Color(0xFF00FF88), Color(0xFFFF006E), Color(0xFFFFBE0B)],
                    numberOfParticles: 20,
                    gravity: 0.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
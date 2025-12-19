import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:uuid/uuid.dart';
import '../models/timetable.dart';
import '../services/firestore_service.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

class TimetableScreen extends StatefulWidget {
  final FirestoreService firestoreService;
  final Function(BuildContext)? onAddPressed;
  
  const TimetableScreen({
    super.key, 
    required this.firestoreService,
    this.onAddPressed,
  });

  @override
  State<TimetableScreen> createState() => TimetableScreenState();
}

class TimetableScreenState extends State<TimetableScreen> {
  String _selectedDay = 'All';
  final List<String> _weekDays = ['All', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];

  Color _getDayColor(String day) {
    switch (day) {
      case 'Monday': return const Color(0xFF5C6BC0);
      case 'Tuesday': return const Color(0xFF00897B);
      case 'Wednesday': return const Color(0xFF7B1FA2);
      case 'Thursday': return const Color(0xFF0097A7);
      case 'Friday': return const Color(0xFFF57C00);
      case 'Saturday': return const Color(0xFF5C6BC0).withOpacity(0.8);
      case 'Sunday': return const Color(0xFF7B1FA2).withOpacity(0.8);
      default: return Colors.grey;
    }
  }

  IconData _getSubjectIcon(String subject) {
    final lower = subject.toLowerCase();
    if (lower.contains('math') || lower.contains('calc')) return Icons.calculate;
    if (lower.contains('english') || lower.contains('literature')) return Icons.book;
    if (lower.contains('science') || lower.contains('physics') || lower.contains('chemistry') || lower.contains('biology')) return Icons.science;
    if (lower.contains('history') || lower.contains('social')) return Icons.public;
    if (lower.contains('computer') || lower.contains('programming') || lower.contains('code')) return Icons.computer;
    if (lower.contains('art') || lower.contains('drawing')) return Icons.palette;
    if (lower.contains('music')) return Icons.music_note;
    if (lower.contains('gym') || lower.contains('physical') || lower.contains('sport')) return Icons.sports;
    return Icons.class_;
  }

  void showAddDialog(BuildContext context, {TimeSlot? slot}) {
    final isEdit = slot != null;
    final subjectCtrl = TextEditingController(text: isEdit ? slot.subject : '');
    final roomCtrl = TextEditingController(text: isEdit ? slot.room : '');
    final teacherCtrl = TextEditingController(text: isEdit ? slot.teacher : '');
    String selectedDay = isEdit ? slot.day : 'Monday';
    TimeOfDay? startTime = isEdit ? _parseTime(slot.time).start : null;
    TimeOfDay? endTime = isEdit ? _parseTime(slot.time).end : null;
    bool isLoading = false;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setStateDialog) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          backgroundColor: isDark ? const Color(0xFF1A1F3A) : Colors.white,
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: _getDayColor(selectedDay).withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(isEdit ? Icons.edit_calendar : Icons.add_box, color: _getDayColor(selectedDay), size: 22),
              ),
              const SizedBox(width: 12),
              Text(isEdit ? 'Edit Class' : 'Add New Class', style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 18, color: isDark ? Colors.white : Colors.grey.shade900)),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Select Day', style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w700, color: isDark ? Colors.grey.shade300 : Colors.grey.shade700)),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(12)),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: selectedDay,
                      dropdownColor: isDark ? const Color(0xFF1A1F3A) : Colors.white,
                      isExpanded: true,
                      items: _weekDays.where((d) => d != 'All').map((day) {
                        return DropdownMenuItem(
                          value: day,
                          child: Row(
                            children: [
                              Container(width: 8, height: 8, decoration: BoxDecoration(color: _getDayColor(day), shape: BoxShape.circle)),
                              const SizedBox(width: 8),
                              Text(day, style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600, color: isDark ? Colors.white : Colors.black87)),
                            ],
                          ),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) setStateDialog(() => selectedDay = value);
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                _buildTextField(subjectCtrl, 'Subject Name', Icons.subject, isDark),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Start Time', style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w700, color: isDark ? Colors.grey.shade300 : Colors.grey.shade700)),
                          const SizedBox(height: 6),
                          InkWell(
                            onTap: () async {
                              final picked = await showTimePicker(context: dialogContext, initialTime: startTime ?? TimeOfDay.now());
                              if (picked != null) setStateDialog(() => startTime = picked);
                            },
                            child: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(10)),
                              child: Row(
                                children: [
                                  Icon(Icons.access_time, size: 16, color: _getDayColor(selectedDay)),
                                  const SizedBox(width: 8),
                                  Text(startTime?.format(dialogContext) ?? '--:--', style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 13, color: isDark ? Colors.white : Colors.black87)),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('End Time', style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w700, color: isDark ? Colors.grey.shade300 : Colors.grey.shade700)),
                          const SizedBox(height: 6),
                          InkWell(
                            onTap: () async {
                              final picked = await showTimePicker(context: dialogContext, initialTime: endTime ?? TimeOfDay.now());
                              if (picked != null) setStateDialog(() => endTime = picked);
                            },
                            child: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(10)),
                              child: Row(
                                children: [
                                  Icon(Icons.access_time, size: 16, color: _getDayColor(selectedDay)),
                                  const SizedBox(width: 8),
                                  Text(endTime?.format(dialogContext) ?? '--:--', style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 13, color: isDark ? Colors.white : Colors.black87)),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                _buildTextField(roomCtrl, 'Room Number (e.g., A-101)', Icons.meeting_room, isDark),
                const SizedBox(height: 14),
                _buildTextField(teacherCtrl, 'Teacher Name', Icons.person, isDark),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: isLoading ? null : () => Navigator.pop(dialogContext),
              child: Text('Cancel', style: GoogleFonts.poppins(color: Colors.grey.shade600, fontWeight: FontWeight.w600)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: _getDayColor(selectedDay),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: isLoading
                  ? null
                  : () async {
                      if (subjectCtrl.text.trim().isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Please enter subject name', style: GoogleFonts.poppins()),
                            backgroundColor: Colors.red.shade400,
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                        return;
                      }
                      if (startTime == null || endTime == null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Please select both start and end time', style: GoogleFonts.poppins()),
                            backgroundColor: Colors.red.shade400,
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                        return;
                      }
                      setStateDialog(() => isLoading = true);
                      final timeStr = '${startTime!.format(dialogContext)} - ${endTime!.format(dialogContext)}';
                      final newSlot = TimeSlot(
                        id: isEdit ? slot.id : const Uuid().v4(),
                        day: selectedDay,
                        subject: subjectCtrl.text.trim(),
                        time: timeStr,
                        room: roomCtrl.text.trim(),
                        teacher: teacherCtrl.text.trim(),
                      );
                      try {
                        if (isEdit) {
                          await widget.firestoreService.updateTimeSlot(newSlot);
                        } else {
                          await widget.firestoreService.addTimeSlot(newSlot);
                        }
                        if (context.mounted) Navigator.pop(dialogContext);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Row(
                                children: [
                                  const Icon(Icons.check_circle, color: Colors.white),
                                  const SizedBox(width: 12),
                                  Text(isEdit ? 'Class updated!' : 'Class added!', style: GoogleFonts.poppins()),
                                ],
                              ),
                              backgroundColor: Colors.green.shade600,
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        }
                      } catch (e) {
                        setStateDialog(() => isLoading = false);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Error: ${e.toString()}', style: GoogleFonts.poppins()),
                              backgroundColor: Colors.red.shade400,
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        }
                      }
                    },
              child: isLoading ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : Text(isEdit ? 'Update' : 'Add', style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.w700)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController ctrl, String label, IconData icon, bool isDark) {
    return TextField(
      controller: ctrl,
      style: GoogleFonts.poppins(fontSize: 14, color: isDark ? Colors.white : Colors.grey.shade900),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: GoogleFonts.poppins(color: Colors.grey.shade600, fontSize: 12),
        prefixIcon: Icon(icon, color: const Color(0xFF5C6BC0)),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: Colors.grey.shade300)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFF5C6BC0), width: 2)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      ),
    );
  }

  ({TimeOfDay start, TimeOfDay end}) _parseTime(String timeStr) {
    try {
      final parts = timeStr.split(' - ');
      if (parts.length == 2) {
        final start = TimeOfDay(hour: int.parse(parts[0].split(':')[0]), minute: int.parse(parts[0].split(':')[1]));
        final end = TimeOfDay(hour: int.parse(parts[1].split(':')[0]), minute: int.parse(parts[1].split(':')[1]));
        return (start: start, end: end);
      }
    } catch (e) {
      debugPrint('Error parsing time: $e');
    }
    return (start: TimeOfDay.now(), end: TimeOfDay.now());
  }

  List<TimeSlot> _filterSlots(List<TimeSlot> slots) {
    if (_selectedDay == 'All') return slots;
    return slots.where((s) => s.day == _selectedDay).toList();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = Theme.of(context).scaffoldBackgroundColor;

    return Scaffold(
      backgroundColor: bgColor,
      body: Column(
        children: [
          Container(
            decoration: BoxDecoration(color: isDark ? const Color(0xFF1A1F3A) : Colors.white, boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)]),
            child: Container(
              height: 70,
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _weekDays.length,
                itemBuilder: (context, index) {
                  final day = _weekDays[index];
                  final isSelected = _selectedDay == day;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      selected: isSelected,
                      label: Text(
                        day == 'All' ? 'All Days' : day.substring(0, 3),
                        style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w700, color: isSelected ? Colors.white : (isDark ? Colors.grey.shade400 : Colors.grey.shade700)),
                      ),
                      onSelected: (selected) => setState(() => _selectedDay = day),
                      selectedColor: day == 'All' ? const Color(0xFF5C6BC0) : _getDayColor(day),
                      backgroundColor: isDark ? Colors.black26 : Colors.grey.shade100,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    ),
                  );
                },
              ),
            ),
          ),
          Expanded(
            child: StreamBuilder<List<TimeSlot>>(
              stream: widget.firestoreService.getTimetable(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.error_outline, size: 80, color: Colors.red.shade300),
                        const SizedBox(height: 16),
                        Text("Error loading timetable", style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.grey.shade900)),
                      ],
                    ),
                  );
                }

                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator(color: Color(0xFF5C6BC0)));

                final allSlots = snapshot.data!;
                final filteredSlots = _filterSlots(allSlots);

                if (filteredSlots.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(padding: const EdgeInsets.all(30), decoration: BoxDecoration(color: const Color(0xFF5C6BC0).withOpacity(0.1), borderRadius: BorderRadius.circular(30)), child: const Icon(Icons.event_busy, size: 80, color: Color(0xFF5C6BC0))),
                        const SizedBox(height: 20),
                        Text(_selectedDay == 'All' ? "No classes added yet" : "No classes on $_selectedDay", textAlign: TextAlign.center, style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.grey.shade900)),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
                  itemCount: filteredSlots.length,
                  itemBuilder: (context, index) {
                    final slot = filteredSlots[index];
                    final dayColor = _getDayColor(slot.day);

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Slidable(
                        key: ValueKey(slot.id),
                        endActionPane: ActionPane(motion: const StretchMotion(), extentRatio: 0.4, children: [
                          SlidableAction(onPressed: (_) => showAddDialog(context, slot: slot), backgroundColor: Colors.blue.shade400, icon: Icons.edit, label: 'Edit', borderRadius: BorderRadius.circular(14)),
                          SlidableAction(onPressed: (_) async { await widget.firestoreService.deleteTimeSlot(slot.id); }, backgroundColor: Colors.red.shade400, icon: Icons.delete, label: 'Delete', borderRadius: BorderRadius.circular(14)),
                        ]),
                        child: Container(
                          decoration: BoxDecoration(color: isDark ? const Color(0xFF1A1F3A) : Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: dayColor.withOpacity(0.2), width: 1.5), boxShadow: [BoxShadow(color: dayColor.withOpacity(0.08), blurRadius: 10, offset: const Offset(0, 3))]),
                          child: ListTile(
                            contentPadding: const EdgeInsets.all(14),
                            leading: Container(
                              width: 50,
                              height: 50,
                              decoration: BoxDecoration(color: dayColor.withOpacity(0.15), borderRadius: BorderRadius.circular(12)),
                              child: Icon(_getSubjectIcon(slot.subject), color: dayColor, size: 24),
                            ),
                            title: Text(slot.subject, style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 15, color: isDark ? Colors.white : Colors.grey.shade900)),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 4),
                                Row(children: [Icon(Icons.access_time, size: 13, color: Colors.grey.shade500), const SizedBox(width: 4), Text(slot.time, style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey.shade600, fontWeight: FontWeight.w500))]),
                                if (slot.room.isNotEmpty) ...[const SizedBox(height: 2), Row(children: [Icon(Icons.meeting_room, size: 13, color: Colors.grey.shade500), const SizedBox(width: 4), Text('Room: ${slot.room}', style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey.shade600))])],
                                if (slot.teacher.isNotEmpty) ...[const SizedBox(height: 2), Row(children: [Icon(Icons.person, size: 13, color: Colors.grey.shade500), const SizedBox(width: 4), Expanded(child: Text(slot.teacher, style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey.shade600)))])],
                              ],
                            ),
                            trailing: Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6), decoration: BoxDecoration(color: dayColor.withOpacity(0.15), borderRadius: BorderRadius.circular(8)), child: Text(slot.day.substring(0, 3), style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w700, color: dayColor))),
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
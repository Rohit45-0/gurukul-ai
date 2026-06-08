import '../../../core/app_export.dart';
import '../exams_screen.dart';

class ExamMarkEntryWidget extends StatefulWidget {
  final ExamItem exam;

  const ExamMarkEntryWidget({super.key, required this.exam});

  @override
  State<ExamMarkEntryWidget> createState() => _ExamMarkEntryWidgetState();
}

class _ExamMarkEntryWidgetState extends State<ExamMarkEntryWidget> {
  final List<Map<String, dynamic>> _students = [
    {'rollNo': '01', 'name': 'Aarav Joshi', 'marks': ''},
    {'rollNo': '02', 'name': 'Aditi Pawar', 'marks': ''},
    {'rollNo': '03', 'name': 'Akash Nair', 'marks': ''},
    {'rollNo': '04', 'name': 'Ananya Kulkarni', 'marks': ''},
    {'rollNo': '05', 'name': 'Arjun Shinde', 'marks': ''},
    {'rollNo': '06', 'name': 'Chaitali Desai', 'marks': ''},
    {'rollNo': '07', 'name': 'Dhruv Mehta', 'marks': ''},
    {'rollNo': '08', 'name': 'Gauri Patil', 'marks': ''},
  ];

  bool _hasError(String val) {
    if (val.isEmpty) return false;
    final n = int.tryParse(val);
    return n == null || n < 0 || n > widget.exam.maxMarks;
  }

  int get _enteredCount =>
      _students.where((s) => (s['marks'] as String).isNotEmpty).length;

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      maxChildSize: 0.95,
      minChildSize: 0.5,
      builder: (ctx, scrollCtrl) {
        return Container(
          decoration: const BoxDecoration(
            color: AppTheme.surfaceColor,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            children: [
              // Handle
              Padding(
                padding: const EdgeInsets.only(top: 12, bottom: 4),
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppTheme.outlineColor,
                    borderRadius: BorderRadius.circular(100),
                  ),
                ),
              ),
              // Header
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            widget.exam.title,
                            style: GoogleFonts.manrope(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.textColor,
                            ),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () => Navigator.pop(ctx),
                          color: AppTheme.mutedColor,
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        _pill(
                          widget.exam.className,
                          AppTheme.primaryContainer,
                          AppTheme.primary700,
                        ),
                        const SizedBox(width: 8),
                        _pill(
                          'Max: ${widget.exam.maxMarks}',
                          AppTheme.warningContainer,
                          AppTheme.warning,
                        ),
                        const SizedBox(width: 8),
                        _pill(
                          '$_enteredCount/${_students.length} entered',
                          AppTheme.successContainer,
                          AppTheme.success,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Divider(height: 24),
              // List
              Expanded(
                child: ListView.separated(
                  controller: scrollCtrl,
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  itemCount: _students.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (ctx, i) {
                    final s = _students[i];
                    final hasErr = _hasError(s['marks'] as String);
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: hasErr
                            ? AppTheme.dangerContainer
                            : AppTheme.bgColor,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: hasErr
                              ? AppTheme.danger.withAlpha(80)
                              : Colors.transparent,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: AppTheme.primaryContainer,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              s['rollNo'] as String,
                              style: GoogleFonts.manrope(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.primary700,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              s['name'] as String,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: AppTheme.textColor,
                              ),
                            ),
                          ),
                          SizedBox(
                            width: 72,
                            child: TextField(
                              keyboardType: TextInputType.number,
                              textAlign: TextAlign.center,
                              style: GoogleFonts.manrope(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: hasErr
                                    ? AppTheme.danger
                                    : AppTheme.textColor,
                              ),
                              decoration: InputDecoration(
                                hintText: '—',
                                hintStyle: GoogleFonts.manrope(
                                  fontSize: 15,
                                  color: AppTheme.mutedColor,
                                ),
                                filled: true,
                                fillColor: AppTheme.surfaceColor,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide: BorderSide.none,
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 8,
                                ),
                              ),
                              onChanged: (val) {
                                setState(() => _students[i]['marks'] = val);
                              },
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              // Submit bar
              Container(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceColor,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withAlpha(15),
                      blurRadius: 12,
                      offset: const Offset(0, -4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(ctx),
                        child: const Text('Save Draft'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: FilledButton.icon(
                        onPressed: () {
                          Navigator.pop(ctx);
                        },
                        icon: const Icon(Icons.check_rounded, size: 18),
                        label: const Text('Submit Marks'),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppTheme.primary700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _pill(String label, Color bg, Color fg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(100),
      ),
      child: Text(
        label,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: fg,
        ),
      ),
    );
  }
}

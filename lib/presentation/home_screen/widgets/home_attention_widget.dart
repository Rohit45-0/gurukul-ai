
import '../../../core/app_export.dart';

class HomeAttentionWidget extends StatelessWidget {
  final ValueChanged<Map<String, dynamic>> onStudentTap;

  const HomeAttentionWidget({super.key, required this.onStudentTap});

  // Mock students needing attention
  static final List<Map<String, dynamic>> _attentionStudents = [
    {
      'name': 'Rohan Deshmukh',
      'rollNo': '08',
      'absentDays': 4,
      'lastSeen': '03 Apr',
      'reason': 'No reason submitted',
      'avatarUrl':
          'https://images.pexels.com/photos/1222271/pexels-photo-1222271.jpeg',
      'avatarSemanticLabel':
          'Young Indian school boy with short hair in school uniform',
    },
    {
      'name': 'Priya Kulkarni',
      'rollNo': '19',
      'absentDays': 3,
      'lastSeen': '04 Apr',
      'reason': 'Medical leave',
      'avatarUrl':
          'https://img.rocket.new/generatedImages/rocket_gen_img_12e164caf-1772529105586.png',
      'avatarSemanticLabel':
          'Young Indian school girl with braided hair in school uniform',
    },
    {
      'name': 'Arjun Shinde',
      'rollNo': '31',
      'absentDays': 3,
      'lastSeen': '04 Apr',
      'reason': 'No reason submitted',
      'avatarUrl':
          'https://img.rocket.new/generatedImages/rocket_gen_img_1384e61b9-1763293617205.png',
      'avatarSemanticLabel': 'Young Indian teenage boy with casual hairstyle',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surfaceColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(15),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            child: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: AppTheme.dangerContainer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.person_off_rounded,
                    color: AppTheme.danger,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Students Need Attention',
                        style: GoogleFonts.manrope(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textColor,
                        ),
                      ),
                      Text(
                        'Absent 3+ consecutive days',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11,
                          color: AppTheme.mutedColor,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.dangerContainer,
                    borderRadius: BorderRadius.circular(100),
                  ),
                  child: Text(
                    '${_attentionStudents.length}',
                    style: GoogleFonts.manrope(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.danger,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _attentionStudents.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, i) {
              final student = _attentionStudents[i];
              return _AttentionStudentRow(
                student: student,
                onTap: () => onStudentTap(student),
              );
            },
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.send_rounded, size: 16),
                label: const Text('Send Parent Notice'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.danger,
                  side: BorderSide(
                    color: AppTheme.danger.withAlpha(102),
                    width: 1.5,
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  textStyle: GoogleFonts.manrope(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AttentionStudentRow extends StatelessWidget {
  final Map<String, dynamic> student;
  final VoidCallback onTap;

  const _AttentionStudentRow({required this.student, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      splashColor: AppTheme.dangerContainer,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: AppTheme.primaryContainer,
              child: ClipOval(
                child: CustomImageWidget(
                  imageUrl: student['avatarUrl'] as String,
                  width: 40,
                  height: 40,
                  fit: BoxFit.cover,
                  semanticLabel: student['avatarSemanticLabel'] as String,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        student['name'] as String,
                        style: GoogleFonts.manrope(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textColor,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Roll ${student['rollNo']}',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11,
                          color: AppTheme.mutedColor,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    student['reason'] as String,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11,
                      color: AppTheme.mutedColor,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.dangerContainer,
                    borderRadius: BorderRadius.circular(100),
                  ),
                  child: Text(
                    'Absent ${student['absentDays']}d',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.danger,
                    ),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'Last: ${student['lastSeen']}',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 10,
                    color: AppTheme.mutedColor,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

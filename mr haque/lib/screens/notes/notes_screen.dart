import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../core/theme/app_theme.dart';
import '../../core/providers/app_provider.dart';
import '../../core/providers/notes_provider.dart';
import '../../core/models/payment.dart';
import '../../core/utils/app_utils.dart';

class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<NotesProvider>().loadNotes();
    });
  }

  void _showAddEditSheet({Note? note}) {
    final titleCtrl = TextEditingController(text: note?.title ?? '');
    final contentCtrl = TextEditingController(text: note?.content ?? '');
    final isHindi = context.read<AppProvider>().isHindi;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: EdgeInsets.fromLTRB(
          20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 20,
        ),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              note == null
                  ? (isHindi ? 'नोट जोड़ें' : 'Add Note')
                  : (isHindi ? 'नोट संपादित करें' : 'Edit Note'),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: titleCtrl,
              decoration: InputDecoration(
                hintText: isHindi ? 'शीर्षक (वैकल्पिक)' : 'Title (optional)',
                prefixIcon: const Icon(Icons.title),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: contentCtrl,
              decoration: InputDecoration(
                hintText: isHindi ? 'नोट लिखें...' : 'Write your note...',
                prefixIcon: const Icon(Icons.notes_rounded),
              ),
              maxLines: 5,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: Text(isHindi ? 'रद्द' : 'Cancel'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () async {
                      if (contentCtrl.text.isEmpty) return;
                      final now = DateTime.now();
                      final newNote = Note(
                        id: note?.id,
                        title: titleCtrl.text.isEmpty ? null : titleCtrl.text,
                        content: contentCtrl.text,
                        date: AppUtils.todayString(),
                        timestamp: now.millisecondsSinceEpoch,
                      );
                      final provider = context.read<NotesProvider>();
                      if (note == null) {
                        await provider.addNote(newNote);
                      } else {
                        await provider.updateNote(newNote);
                      }
                      if (ctx.mounted) Navigator.pop(ctx);
                    },
                    child: Text(isHindi ? 'सेव' : 'Save'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isHindi = context.watch<AppProvider>().isHindi;
    final notesProvider = context.watch<NotesProvider>();
    final notes = notesProvider.notes;

    return Scaffold(
      appBar: AppBar(
        title: Text(isHindi ? 'नोट्स' : 'Notes'),
      ),
      body: notes.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.note_add_outlined, size: 80, color: Colors.grey[300]),
                  const SizedBox(height: 16),
                  Text(
                    isHindi ? 'कोई नोट नहीं' : 'No notes yet',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppTheme.textSecondary),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    isHindi ? '+ बटन दबाकर नोट जोड़ें' : 'Tap + to add a note',
                    style: const TextStyle(fontSize: 14, color: AppTheme.textHint),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: notes.length,
              itemBuilder: (_, i) {
                final note = notes[i];
                return Dismissible(
                  key: Key('note_${note.id}'),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    decoration: BoxDecoration(
                      color: AppTheme.dangerRed,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(Icons.delete_rounded, color: Colors.white),
                  ),
                  onDismissed: (_) {
                    notesProvider.deleteNote(note.id!);
                  },
                  child: _NoteCard(
                    note: note,
                    isHindi: isHindi,
                    onEdit: () => _showAddEditSheet(note: note),
                    onShare: () {
                      final text = note.title != null
                          ? '${note.title}\n\n${note.content}'
                          : note.content;
                      Share.share(text);
                    },
                    onCopy: () {
                      final text = note.title != null
                          ? '${note.title}\n\n${note.content}'
                          : note.content;
                      Clipboard.setData(ClipboardData(text: text));
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(isHindi ? 'कॉपी हो गया' : 'Copied!')),
                      );
                    },
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'add_note_fab',
        onPressed: () => _showAddEditSheet(),
        child: const Icon(Icons.add_rounded),
      ),
    );
  }
}

class _NoteCard extends StatelessWidget {
  final Note note;
  final bool isHindi;
  final VoidCallback onEdit;
  final VoidCallback onShare;
  final VoidCallback onCopy;

  const _NoteCard({
    required this.note,
    required this.isHindi,
    required this.onEdit,
    required this.onShare,
    required this.onCopy,
  });

  @override
  Widget build(BuildContext context) {
    final colors = [
      const Color(0xFFFFF9C4),
      const Color(0xFFE8F5E9),
      const Color(0xFFE3F2FD),
      const Color(0xFFFCE4EC),
      const Color(0xFFF3E5F5),
    ];
    final color = colors[note.id! % colors.length];

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (note.title != null)
            Text(
              note.title!,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary,
              ),
            ),
          if (note.title != null) const SizedBox(height: 6),
          Text(
            note.content,
            style: const TextStyle(
              fontSize: 14,
              color: AppTheme.textPrimary,
              height: 1.4,
            ),
            maxLines: 5,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Text(
                AppUtils.formatDate(note.date),
                style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary),
              ),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.copy_rounded, size: 18),
                onPressed: onCopy,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
              ),
              IconButton(
                icon: const Icon(Icons.share_rounded, size: 18),
                onPressed: onShare,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
              ),
              IconButton(
                icon: const Icon(Icons.edit_rounded, size: 18, color: AppTheme.primaryBlue),
                onPressed: onEdit,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

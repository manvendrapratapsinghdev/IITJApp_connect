import 'package:flutter/material.dart';
import 'package:student/utils/utilities.dart';
import '../constants/spacing.dart';
import '../constants/theme.dart';
import '../models/note.dart' as NoteModel;
import '../models/subject_detail.dart';
import '../services/subject_service.dart';
import 'create_note_screen.dart';

class SubjectNotesScreen extends StatefulWidget {
  final int subjectId;

  const SubjectNotesScreen({
    super.key,
    required this.subjectId,
  });

  @override
  State<SubjectNotesScreen> createState() => _SubjectNotesScreenState();
}

class _SubjectNotesScreenState extends State<SubjectNotesScreen> {
  late Future<List<NoteModel.Note>> _notesFuture;
  late Future<SubjectDetail> _subjectDetailFuture;
  late final SubjectService _subjectService;
  List<NoteModel.Note> _notes =
      []; // Keep local copy of notes for state management

  @override
  void initState() {
    super.initState();
    _subjectService = SubjectService();
    _notesFuture = _fetchNotes();
    _subjectDetailFuture = _subjectService.getSubjectDetail(widget.subjectId);
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<List<NoteModel.Note>> _fetchNotes({bool isForced = false}) async {
    try {
      final notes =
          await _subjectService.getNotes(widget.subjectId, isReload: isForced);
      _notes = notes; // Update local copy
      return notes;
    } catch (e) {
      throw Exception('Error fetching notes: $e');
    }
  }

  // Delete note method
  Future<void> _deleteNote(NoteModel.Note note) async {
    // Show confirmation dialog
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Note'),
        content: const Text(
            'Are you sure you want to delete this note? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        // Show loading indicator
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => const Center(
            child: CircularProgressIndicator(),
          ),
        );

        await _subjectService.deleteNote(widget.subjectId, note.noteId);

        // Close loading dialog
        Navigator.of(context).pop();

        // Remove note from local list
        setState(() {
          _notes.removeWhere((n) => n.noteId == note.noteId);
          _notesFuture =
              Future.value(_notes); // Update future with current list
          _fetchNotes(isForced: true);
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Note deleted successfully'),
            backgroundColor: AppColors.success,
          ),
        );
      } catch (error) {
        // Close loading dialog if still open
        Navigator.of(context).pop();

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error deleting note: $error'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  Future<void> _navigateToCreateNote() async {
    final result = await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => CreateNoteScreen(
          subjectId: widget.subjectId,
        ),
      ),
    );

    // Refresh the notes if a note was created
    if (result == true) {
      setState(() {
        _notesFuture = _fetchNotes(isForced: true);
      });
    }
  }

  Widget _buildNoteCard(NoteModel.Note note) {
    return Card(
      color: AppColors.card,
      elevation: AppSpacing.cardElevation,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.cardBorderRadius),
        side: BorderSide(
          color: AppColors.border,
          width: 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title Row
            Text(
              note.title,
              style: AppTextStyles.subheading.copyWith(
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
            const SizedBox(height: 12),
            // URL (clickable)
            InkWell(
              onTap: () => Utilities.openUrl(context, note.url),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                decoration: BoxDecoration(
                  color: AppColors.text.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.accent, width: 1),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.open_in_new,
                        color: AppColors.linkColor, size: 18),
                    const SizedBox(width: 8),
                    Text(
                      'Open Notes',
                      style: AppTextStyles.link.copyWith(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(Icons.arrow_forward_ios,
                        color: AppColors.linkColor, size: 14),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Divider(thickness: 0.3, color: AppColors.border),
            const SizedBox(height: 4),
            // Uploaded By with circular profile (matching stream detail format)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.border.withOpacity(0.3),
                      width: 2,
                    ),
                  ),
                  child: CircleAvatar(
                    radius: 20,
                    backgroundColor: AppColors.background,
                    child: Text(
                      note.uploadedBy.name[0],
                      style: AppTextStyles.body.copyWith(
                        color: AppColors.text,
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        note.uploadedBy.name,
                        style: AppTextStyles.body
                            .copyWith(fontWeight: FontWeight.w600),
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        Utilities.formatPostDate(
                            note.createdAt, note.uploadedAt),
                        style: AppTextStyles.bodySmall
                            .copyWith(color: AppColors.text.withOpacity(0.7)),
                      ),
                    ],
                  ),
                ),
                // Three-dot menu - show for note owner OR admin
                (() {
                  final canDelete = Utilities.canManagePost(
                      note.uploadedBy.userId.toString());
                  if (!canDelete) {
                    return const SizedBox.shrink();
                  }
                  return PopupMenuButton<String>(
                    onSelected: (value) {
                      if (value == 'delete') {
                        _deleteNote(note);
                      }
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(Icons.delete,
                                size: 20, color: AppColors.error),
                            SizedBox(width: 8),
                            Text('Delete Note'),
                          ],
                        ),
                      ),
                    ],
                    icon: Icon(
                      Icons.more_vert,
                      color: AppColors.text,
                      size: 20,
                    ),
                    offset: const Offset(0, 40),
                  );
                })(),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      floatingActionButton: FloatingActionButton(
        onPressed: _navigateToCreateNote,
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.accent,
        elevation: 16,
        shape: CircleBorder(
          side: BorderSide(color: AppColors.accent, width: 3),
        ),
        child: const Icon(Icons.add, size: 32),
      ),
      appBar: AppBar(
        title: FutureBuilder<SubjectDetail>(
          future: _subjectDetailFuture,
          builder: (context, snapshot) {
            if (snapshot.hasData) {
              final subjectName = snapshot.data!.name;
              final truncatedName = subjectName.length > 20
                  ? '${subjectName.substring(0, 20)}...'
                  : subjectName;
              return Text('Notes - $truncatedName',
                  style: AppTextStyles.heading);
            }
            return Text('Subject Notes', style: AppTextStyles.heading);
          },
        ),
        backgroundColor: AppColors.header,
        foregroundColor: AppColors.text,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: FutureBuilder<List<NoteModel.Note>>(
          future: _notesFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(AppColors.text),
                ),
              );
            }

            if (snapshot.hasError) {
              return Center(
                child: Text(
                  'Error: ${snapshot.error}',
                  style: TextStyle(color: AppColors.text),
                ),
              );
            }

            final notes = snapshot.data ?? [];

            // Update local notes if different
            if (notes != _notes) {
              _notes = notes;
            }

            if (_notes.isEmpty) {
              return Center(
                child: Text(
                  'No notes available',
                  style: AppTextStyles.noText,
                ),
              );
            }

            return ListView.builder(
              itemCount: _notes.length,
              itemBuilder: (context, index) => _buildNoteCard(_notes[index]),
            );
          },
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:mynotes/core/common_widgets/custom_app_bar.dart';
import 'package:mynotes/core/common_widgets/custom_note_card.dart';
import 'package:mynotes/core/common_widgets/custom_snackbar.dart';
import 'package:mynotes/core/theme/app_colors.dart';
import 'package:mynotes/features/home/controller/note_controller.dart';
import 'package:mynotes/features/home/model/note_model.dart';
import 'package:mynotes/features/home/screen/widgets/empty_state.dart';
import 'package:mynotes/features/home/screen/widgets/note_form_dialog.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final NoteController _controller;

  @override
  void initState() {
    super.initState();
    _controller = NoteController(
      onNotesLoaded: () {
        if (mounted) {
          setState(() {});
          FlutterNativeSplash.remove();
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: 'Sticky Notes',
        backgroundColor: AppColors.primary,
      ),
      body: _buildBody(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddNoteDialog,
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add),
        label: const Text('Add Note'),
      ),
    );
  }

  Widget _buildBody() {
    if (_controller.noteCount == 0) {
      return EmptyState(onAddNote: _showAddNoteDialog);
    }

    final pinnedNotes = _controller.getPinnedNotes();
    final unpinnedNotes = _controller.getUnpinnedNotes();

    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        if (pinnedNotes.isNotEmpty) ...[
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Row(
                children: [
                  Icon(
                    Icons.push_pin_outlined,
                    color: AppColors.textSecondary,
                    size: 16,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'PINNED',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.textSecondary,
                      letterSpacing: 1.0,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 215,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                itemCount: pinnedNotes.length,
                itemBuilder: (context, index) {
                  final note = pinnedNotes[index];
                  return SizedBox(
                    width: 180,
                    child: CustomNoteCard(
                      content: note.content,
                      onEdit: () => _showEditNoteDialogFromCard(note),
                      onDelete: () => _deleteNote(note),
                      onPin: () => _togglePin(note),
                      isPinned: note.isPinned,
                      noteColor: note.noteColor,
                    ),
                  );
                },
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 20)),
        ],
        if (unpinnedNotes.isNotEmpty) ...[
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text(
                pinnedNotes.isEmpty ? 'NOTES' : 'OTHERS',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.textSecondary,
                  letterSpacing: 1.0,
                  fontSize: 12,
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.85,
                crossAxisSpacing: 6,
                mainAxisSpacing: 6,
              ),
              delegate: SliverChildBuilderDelegate((context, index) {
                final note = unpinnedNotes[index];
                return CustomNoteCard(
                  content: note.content,
                  onEdit: () => _showEditNoteDialogFromCard(note),
                  onDelete: () => _deleteNote(note),
                  onPin: () => _togglePin(note),
                  isPinned: note.isPinned,
                  noteColor: note.noteColor,
                );
              }, childCount: unpinnedNotes.length),
            ),
          ),
        ],
        // spacing at the bottom so the Extended FAB doesn't overlay last items
        const SliverToBoxAdapter(child: SizedBox(height: 90)),
      ],
    );
  }

  void _showAddNoteDialog() {
    showDialog(context: context, builder: (context) => NoteFormDialog()).then((
      note,
    ) {
      if (note != null) {
        _controller.addNote(note);
        CustomSnackBar.showSuccess(context, 'Note added successfully!');
        setState(() {});
      }
    });
  }

  void _showEditNoteDialog(NoteModel note) {
    showDialog(
      context: context,
      builder: (context) => NoteFormDialog(note: note),
    ).then((updatedNote) {
      if (updatedNote != null) {
        final index = _controller.notes.indexWhere((n) => n.id == note.id);
        if (index != -1) {
          _controller.updateNote(index, updatedNote);
          CustomSnackBar.showSuccess(context, 'Note updated successfully!');
          setState(() {});
        }
      }
    });
  }

  void _showEditNoteDialogFromCard(NoteModel note) {
    _showEditNoteDialog(note);
  }

  void _deleteNote(NoteModel note) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Note'),
        content: const Text('Are you sure you want to delete this note?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              _controller.removeNoteById(note.id);
              Navigator.pop(context);
              CustomSnackBar.showSuccess(context, 'Note deleted!');
              setState(() {});
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _togglePin(NoteModel note) {
    final index = _controller.notes.indexWhere((n) => n.id == note.id);
    if (index != -1) {
      _controller.togglePin(index);
      CustomSnackBar.showSuccess(
        context,
        note.isPinned ? 'Note unpinned!' : 'Note pinned!',
      );
      setState(() {});
    }
  }
}

import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class CustomNoteCard extends StatefulWidget {
  final String content;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final VoidCallback? onPin;
  final bool isPinned;
  final Color? noteColor;

  const CustomNoteCard({
    super.key,
    required this.content,
    this.onEdit,
    this.onDelete,
    this.onPin,
    this.isPinned = false,
    this.noteColor,
  });

  @override
  State<CustomNoteCard> createState() => _CustomNoteCardState();
}

class _CustomNoteCardState extends State<CustomNoteCard> {
  bool _isHovered = false;

  Color _getDarkAccentColor(Color noteColor) {
    // High-contrast, handcrafted accent colors for predefined note templates
    if (noteColor == AppColors.noteYellow) {
      return const Color(0xFFD84315); // Deep Rust/Orange to stand out clearly on Amber/Yellow
    } else if (noteColor == AppColors.noteBlue) {
      return const Color(0xFF0D47A1); // Deep Dark Cobalt Blue
    } else if (noteColor == AppColors.noteGreen) {
      return const Color(0xFF1B5E20); // Deep Forest Green
    } else if (noteColor == AppColors.noteRed) {
      return const Color(0xFFB71C1C); // Deep Velvet Red
    } else if (noteColor == AppColors.notePurple) {
      return const Color(0xFF4A148C); // Deep Royal Purple
    }
    // Dynamic HSL darkening math fallback to support any custom note color elegantly
    final hsl = HSLColor.fromColor(noteColor);
    return hsl.withLightness((hsl.lightness - 0.45).clamp(0.12, 0.42)).toColor();
  }

  @override
  Widget build(BuildContext context) {
    final cardColor = widget.noteColor ?? AppColors.noteYellow;
    final accentColor = _getDarkAccentColor(cardColor);
    
    return Padding(
      padding: const EdgeInsets.all(6.0),
      child: MouseRegion(
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        child: GestureDetector(
          onTap: widget.onEdit,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 180,
            height: 200,
            transform: Matrix4.translationValues(0.0, _isHovered ? -5.0 : 0.0, 0.0),
            child: Container(
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Colors.black.withOpacity(0.04),
                  width: 1.0,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(_isHovered ? 0.18 : 0.10),
                    offset: Offset(0, _isHovered ? 10 : 4),
                    blurRadius: _isHovered ? 16 : 6,
                    spreadRadius: 0,
                  ),
                ],
              ),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  // Realistic frosted tape effect at the top
                  Positioned(
                    top: -8,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: Transform.rotate(
                        angle: -0.04,
                        child: Container(
                          width: 55,
                          height: 18,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.4),
                            borderRadius: BorderRadius.circular(2),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.03),
                                blurRadius: 1,
                                offset: const Offset(0, 1),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  
                  // Pin indicator on top right
                  if (widget.isPinned)
                    Positioned(
                      top: 12,
                      right: 12,
                      child: Icon(
                        Icons.push_pin_rounded,
                        color: accentColor.withOpacity(0.9),
                        size: 14,
                      ),
                    ),
                  
                  // Content
                  Positioned.fill(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(14, 18, 14, 44),
                      child: SingleChildScrollView(
                        child: Text(
                          widget.content,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: accentColor.withOpacity(0.85),
                            height: 1.4,
                            letterSpacing: 0.15,
                          ),
                          maxLines: 6,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ),
                  
                  // Action buttons (always visible with slight fade, clean and borderless)
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.02),
                        borderRadius: const BorderRadius.only(
                          bottomLeft: Radius.circular(12),
                          bottomRight: Radius.circular(12),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          if (widget.onPin != null)
                            _buildActionButton(
                              icon: widget.isPinned 
                                  ? Icons.push_pin_rounded 
                                  : Icons.push_pin_outlined,
                              color: widget.isPinned 
                                  ? accentColor 
                                  : accentColor.withOpacity(0.5),
                              onTap: widget.onPin!,
                              tooltip: widget.isPinned ? 'Unpin' : 'Pin',
                            ),
                          const SizedBox(width: 2),
                          if (widget.onEdit != null)
                            _buildActionButton(
                              icon: Icons.edit_outlined,
                              color: accentColor.withOpacity(0.7),
                              onTap: widget.onEdit!,
                              tooltip: 'Edit',
                            ),
                          const SizedBox(width: 2),
                          if (widget.onDelete != null)
                            _buildActionButton(
                              icon: Icons.delete_outline_rounded,
                              color: accentColor.withOpacity(0.7),
                              onTap: widget.onDelete!,
                              tooltip: 'Delete',
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
    required String tooltip,
  }) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.all(6.0),
            child: Icon(
              icon,
              size: 16,
              color: color,
            ),
          ),
        ),
      ),
    );
  }
}
import 'package:flutter/material.dart';

class JobActionsToolbar extends StatelessWidget {
  final VoidCallback onView;
  final VoidCallback onEdit;
  final VoidCallback onShare;
  final VoidCallback onDelete;
  final String status;
  
  const JobActionsToolbar({
    super.key,
    required this.onView,
    required this.onEdit,
    required this.onShare,
    required this.onDelete,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(8),
          bottomRight: Radius.circular(8),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildActionButton(
            Icons.remove_red_eye_outlined,
            'View',
            Colors.blue,
            onView,
          ),
          _buildActionButton(
            Icons.edit_outlined,
            'Edit',
            Colors.green,
            onEdit,
          ),
          if (status == 'active') 
            _buildActionButton(
              Icons.share_outlined,
              'Share',
              Colors.purple,
              onShare,
            ),
          _buildActionButton(
            Icons.delete_outlined,
            'Delete',
            Colors.red,
            onDelete,
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(IconData icon, String label, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(4),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 8,
                fontWeight: FontWeight.w500,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
import 'package:flutter/material.dart';

class EmployerBottomNav extends StatefulWidget {
  final int initialIndex;
  final Function(int)? onIndexChanged;

  const EmployerBottomNav({
    super.key,
    this.initialIndex = 0,
    this.onIndexChanged,
  });

  @override
  State<EmployerBottomNav> createState() => _EmployerBottomNavState();
}

class _EmployerBottomNavState extends State<EmployerBottomNav> {
  late int _selectedIndex;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialIndex;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade300,
            blurRadius: 3,
            offset: const Offset(0, -1),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 50,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(0, Icons.home_outlined, Icons.home, 'Home'),
              _buildNavItem(1, Icons.work_outline, Icons.work, 'Jobs'),
              _buildNavItem(2, Icons.people_outline, Icons.people, 'Applicants'),
              _buildNavItem(3, Icons.chat_outlined, Icons.chat, 'Messages'),
              _buildNavItem(4, Icons.bar_chart_outlined, Icons.bar_chart, 'Analytics'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, IconData icon, IconData activeIcon, String label) {
    final isSelected = _selectedIndex == index;
    
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedIndex = index;
        });
        if (widget.onIndexChanged != null) {
          widget.onIndexChanged!(index);
        }
      },
      child: SizedBox(
        width: 56,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isSelected ? activeIcon : icon,
              color: isSelected ? const Color(0xFF2575FC) : Colors.grey.shade600,
              size: 18,
            ),
            const SizedBox(height: 1),
            Text(
              label,
              style: TextStyle(
                fontSize: 8,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                color: isSelected ? const Color(0xFF2575FC) : Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
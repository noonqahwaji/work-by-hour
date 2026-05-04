import 'package:flutter/material.dart';

class JobFilterChips extends StatefulWidget {
  final Function(String) onFilterChanged;

  const JobFilterChips({
    super.key,
    required this.onFilterChanged,
  });

  @override
  State<JobFilterChips> createState() => _JobFilterChipsState();
}

class _JobFilterChipsState extends State<JobFilterChips> {
  String _selectedFilter = 'all';

  final List<Map<String, dynamic>> filters = [
    {'label': 'All', 'value': 'all'},
    {'label': 'Active', 'value': 'active'},
    {'label': 'Draft', 'value': 'draft'},
    {'label': 'Closed', 'value': 'closed'},
    {'label': 'Expiring Soon', 'value': 'expiring'},
  ];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: filters.map((filter) {
          final isSelected = _selectedFilter == filter['value'];
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              label: Text(
                filter['label'],
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                  color: isSelected ? Colors.white : Colors.grey.shade700,
                ),
              ),
              selected: isSelected,
              onSelected: (selected) {
                setState(() {
                  _selectedFilter = filter['value'];
                  widget.onFilterChanged(_selectedFilter);
                });
              },
              backgroundColor: Colors.grey.shade100,
              selectedColor: const Color(0xFF2575FC),
              side: BorderSide(
                color: isSelected ? const Color(0xFF2575FC) : Colors.grey.shade300,
                width: 1,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            ),
          );
        }).toList(),
      ),
    );
  }
}
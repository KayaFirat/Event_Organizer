import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/event_provider.dart';
import '../../core/constants/app_colors.dart';

class FilterChipBar extends StatelessWidget {
  const FilterChipBar({super.key});

  static const _filters = [
    ('all', 'All'),
    ('once', 'Once'),
    ('daily', 'Daily'),
    ('weekly', 'Weekly'),
    ('monthly', 'Monthly'),
    ('custom', 'Custom'),
  ];

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<EventProvider>();
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _filters.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final (value, label) = _filters[i];
          final selected = provider.filter == value;
          final color = AppColors.forType(value);
          return AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            child: FilterChip(
              label: Text(label),
              selected: selected,
              onSelected: (_) => provider.setFilter(value),
              selectedColor: color.withOpacity(0.2),
              backgroundColor: const Color(0xFF1C1C1E),
              checkmarkColor: color,
              labelStyle: TextStyle(
                color: selected ? color : const Color(0xFF8E8E93),
                fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                fontSize: 13,
              ),
              side: BorderSide(
                color: selected ? color : const Color(0xFF3A3A3C),
                width: selected ? 1.5 : 0.5,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              showCheckmark: false,
              padding: const EdgeInsets.symmetric(horizontal: 8),
            ),
          );
        },
      ),
    );
  }
}

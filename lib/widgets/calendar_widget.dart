import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class CalendarWidget extends StatelessWidget {
  final DateTime selectedDate;
  final Function(DateTime) onDateSelected;

  const CalendarWidget({
    super.key,
    required this.selectedDate,
    required this.onDateSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_left),
                  onPressed: () => onDateSelected(
                    DateTime(selectedDate.year, selectedDate.month - 1, 1),
                  ),
                ),
                Text(
                  DateFormat.yMMMM('ru_RU').format(selectedDate),
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                IconButton(
                  icon: const Icon(Icons.arrow_right),
                  onPressed: () => onDateSelected(
                    DateTime(selectedDate.year, selectedDate.month + 1, 1),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
              ),
              itemCount: 42, // Достаточно для любого месяца
              itemBuilder: (context, index) {
                final firstDayOfMonth = DateTime(selectedDate.year, selectedDate.month, 1);
                final startDay = firstDayOfMonth.weekday; // 1-7 for Mon-Sun
                final day = index - startDay + 1;

                if (day <= 0 || day > DateTime(selectedDate.year, selectedDate.month + 1, 0).day) {
                  return const SizedBox();
                }

                final dayDate = DateTime(selectedDate.year, selectedDate.month, day);
                final isSelected = selectedDate.day == day;

                return InkWell(
                  onTap: () => onDateSelected(dayDate),
                  child: Center(
                    child: CircleAvatar(
                      backgroundColor: isSelected
                          ? Theme.of(context).colorScheme.primary
                          : Colors.transparent,
                      child: Text(
                        '$day',
                        style: TextStyle(
                          color: isSelected
                              ? Theme.of(context).colorScheme.onPrimary
                              : Theme.of(context).colorScheme.onSurface,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

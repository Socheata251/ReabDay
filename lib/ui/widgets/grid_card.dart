import 'package:flutter/material.dart';
import '../../model/goal.dart';

class GridCard extends StatelessWidget {
  final Goal goal;
  final VoidCallback onTap;
  const GridCard({super.key, required this.goal, required this.onTap});

  @override
  Widget build(BuildContext context) {
    // No deadline: show the progress instead.
    String number = '${goal.percent}%';
    String label = 'Done';

    final deadline = goal.deadline;
    if (deadline != null) {
      final left = deadline.difference(DateTime.now());
      if (left.isNegative) {
        number = '${-left.inDays}';
        label = 'Days Since';
      } else if (left.inDays > 0) {
        number = '${left.inDays}';
        label = 'Days Until';
      } else {
        number = '${left.inHours}';
        label = 'Hours Until';
      }
    }

    const white = TextStyle(color: Colors.white, fontSize: 16);

    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset('assets/images/${goal.category.name}.jpg', fit: BoxFit.cover),
            Container(color: Colors.black38), // makes the text easy to read
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(goal.title, style: white, maxLines: 1, overflow: TextOverflow.ellipsis),
                  Text(number, style: white.copyWith(fontSize: 52)),
                  Text(label, style: white),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
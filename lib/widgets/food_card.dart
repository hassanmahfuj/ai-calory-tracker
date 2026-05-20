import 'package:flutter/material.dart';
import '../models/food_entry.dart';

class FoodCard extends StatefulWidget {
  final FoodEntry entry;
  final VoidCallback onDelete;

  const FoodCard({super.key, required this.entry, required this.onDelete});

  @override
  State<FoodCard> createState() => _FoodCardState();
}

class _FoodCardState extends State<FoodCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final e = widget.entry;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        color: const Color(0xFF111111),
        border: Border.all(color: const Color(0xFF1A1A1A)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          InkWell(
            onTap: () => setState(() => _expanded = !_expanded),
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                e.food,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                  color: Colors.white,
                                ),
                                overflow: _expanded ? TextOverflow.visible : TextOverflow.ellipsis,
                                maxLines: _expanded ? null : 1,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              e.time,
                              style: const TextStyle(
                                fontFamily: 'DMMono',
                                fontSize: 10,
                                color: Color(0xFF888888),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Row(
                          children: [
                            _macro('${e.calories.round()} kcal', const Color(0xFFC8FF57)),
                            const SizedBox(width: 10),
                            _macro('P ${e.protein.round()}g', const Color(0xFF5EEAD4)),
                            const SizedBox(width: 10),
                            _macro('C ${e.carbs.round()}g', const Color(0xFFFBBF24)),
                            const SizedBox(width: 10),
                            _macro('F ${e.fat.round()}g', const Color(0xFFF87171)),
                          ],
                        ),
                      ],
                    ),
                  ),
                  AnimatedRotation(
                    duration: const Duration(milliseconds: 200),
                    turns: _expanded ? 0.5 : 0,
                    child: const Text(
                      '▼',
                      style: TextStyle(color: Color(0xFF555555), fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (_expanded) ...[
            Container(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Divider(color: Color(0xFF1A1A1A), height: 1),
                  const SizedBox(height: 10),
                  Text(
                    e.note,
                    style: const TextStyle(fontSize: 12, color: Color(0xFF888888), height: 1.5),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _detailBox('Fiber', e.fiber, const Color(0xFFA78BFA)),
                      const SizedBox(width: 8),
                      _detailBox('Sugar', e.sugar, const Color(0xFFFB923C)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '"${e.raw}"',
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF888888),
                      fontFamily: 'DMMono',
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                  const SizedBox(height: 10),
                  _deleteButton(),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _macro(String text, Color color) {
    return Text(
      text,
      style: TextStyle(
        fontFamily: 'DMMono',
        fontSize: 11,
        color: color,
      ),
    );
  }

  Widget _detailBox(String label, double value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: const Color(0xFF0D0D0D),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 10,
                color: Color(0xFF888888),
                fontFamily: 'DMMono',
              ),
            ),
            const SizedBox(height: 2),
            RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: '${value.round()}',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: color),
                  ),
                  TextSpan(
                    text: 'g',
                    style: TextStyle(fontSize: 10, color: color.withValues(alpha: 0.5)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _deleteButton() {
    return GestureDetector(
      onTapDown: (_) => setState(() {}),
      onTapUp: (_) {
        widget.onDelete();
      },
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xFF2A1A1A)),
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Text(
            'Remove entry',
            style: TextStyle(
              color: Color(0xFF664444),
              fontFamily: 'DMMono',
              fontSize: 11,
            ),
          ),
        ),
      ),
    );
  }
}

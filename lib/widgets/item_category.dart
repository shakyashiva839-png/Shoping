import 'package:flutter/material.dart';

class ItemCategory extends StatelessWidget {
  final String title;
  final String image;
  final Color color;
  final TextStyle? textStyle;
  final bool isSelected;
  final VoidCallback? onTap;

  const ItemCategory({
    super.key,
    required this.title,
    required this.image,
    required this.color,
    this.textStyle,
    this.isSelected = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 82,
        margin: const EdgeInsets.only(right: 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              height: 62,
              width: 62,
              decoration: BoxDecoration(
                color: isSelected ? Colors.orange : color.withValues(alpha: 0.9),
                borderRadius: BorderRadius.circular(18),
                border: isSelected
                    ? Border.all(color: Colors.white, width: 2.5)
                    : null,
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: Colors.orange.withValues(alpha: 0.45),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ]
                    : null,
              ),
              child: Padding(
                padding: const EdgeInsets.all(13),
                child: Image.asset(
                  "assets/icons/$image",
                  errorBuilder: (_, _, _) =>
                      const Icon(Icons.category, color: Colors.white),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style:
                  textStyle ??
                  TextStyle(
                    color: isSelected ? Colors.orange : Colors.white,
                    fontSize: 13,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

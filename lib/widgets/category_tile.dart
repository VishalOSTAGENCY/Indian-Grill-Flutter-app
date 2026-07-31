import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../core/models/category.dart';
import '../core/theme/app_theme.dart';
import 'app_network_image.dart';

/// Round-image "order strip" tile from the home page (`.ig-order-tile`).
class CategoryTile extends StatelessWidget {
  const CategoryTile({super.key, required this.category, required this.onTap});

  final Category category;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: SizedBox(
        width: 104,
        child: Column(
          children: [
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.gold, width: 2),
              ),
              padding: const EdgeInsets.all(3),
              child: ClipOval(
                child: AppNetworkImage(
                  url: category.imageUrl,
                  width: 88,
                  height: 88,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              category.name,
              maxLines: 2,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: AppTheme.heading(fontSize: 12, fontWeight: FontWeight.w600),
            ),
            Text(
              '${category.count} items',
              style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
            ),
          ],
        ),
      ),
    );
  }
}

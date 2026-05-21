import 'package:flutter/material.dart';
import '../theme.dart';
import 'ui_kit.dart';

class ChefCard extends StatelessWidget {
  final String chefName;
  final String? mealItem;
  final int? price;
  final int? monthlyPlanPrice;
  final String location;
  final String ratingLabel;
  final double matchScore;
  final String matchReason;
  final bool deliveryAvailable;
  final bool isSelected;
  final VoidCallback? onTap;
  final int index;

  const ChefCard({
    super.key,
    required this.chefName,
    this.mealItem,
    this.price,
    this.monthlyPlanPrice,
    this.location = '',
    this.ratingLabel = 'New',
    this.matchScore = 0,
    this.matchReason = '',
    this.deliveryAvailable = true,
    this.isSelected = false,
    this.onTap,
    this.index = 0,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
      margin: const EdgeInsets.only(bottom: 14),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: isSelected
                  ? LinearGradient(
                      colors: [
                        AppTheme.saffron.withValues(alpha: 0.2),
                        AppTheme.bgCardElevated.withValues(alpha: 0.9),
                      ],
                    )
                  : AppTheme.cardGradient,
              border: Border.all(
                color: isSelected
                    ? AppTheme.saffron.withValues(alpha: 0.7)
                    : Colors.white.withValues(alpha: 0.08),
                width: isSelected ? 1.5 : 1,
              ),
              boxShadow: [
                if (isSelected)
                  BoxShadow(
                    color: AppTheme.saffron.withValues(alpha: 0.25),
                    blurRadius: 20,
                    spreadRadius: -4,
                  ),
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.35),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          gradient: AppTheme.warmGradient,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Center(
                          child: Text(
                            '${index + 1}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              chefName,
                              style: const TextStyle(
                                color: AppTheme.textPrimary,
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Icon(
                                  Icons.location_on_outlined,
                                  size: 13,
                                  color: AppTheme.textMuted.withValues(alpha: 0.9),
                                ),
                                const SizedBox(width: 3),
                                Expanded(
                                  child: Text(
                                    location,
                                    style: const TextStyle(
                                      color: AppTheme.textSecondary,
                                      fontSize: 12,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      MatchScoreBadge(score: matchScore),
                    ],
                  ),
                  const SizedBox(height: 14),
                  if (mealItem != null || monthlyPlanPrice != null) ...[
                    Row(
                      children: [
                        Icon(
                          mealItem != null ? Icons.restaurant_menu : Icons.calendar_month,
                          size: 16,
                          color: AppTheme.mango,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            mealItem ?? 'Monthly Plan',
                            style: const TextStyle(
                              color: AppTheme.textPrimary,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Text(
                          price != null
                              ? 'Rs. $price'
                              : monthlyPlanPrice != null
                                  ? 'Rs. $monthlyPlanPrice/mo'
                                  : '',
                          style: const TextStyle(
                            color: AppTheme.mango,
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                  ],
                  Row(
                    children: [
                      _metaChip(
                        ratingLabel == 'New' ? Icons.fiber_new : Icons.star_rounded,
                        ratingLabel == 'New' ? 'New' : '⭐ $ratingLabel',
                        ratingLabel == 'New' ? AppTheme.mango : AppTheme.mintConfirm,
                      ),
                      const SizedBox(width: 8),
                      _metaChip(
                        deliveryAvailable ? Icons.delivery_dining : Icons.storefront,
                        deliveryAvailable ? 'Delivery' : 'Pickup',
                        AppTheme.textMuted,
                      ),
                    ],
                  ),
                  if (matchReason.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            AppTheme.aiViolet.withValues(alpha: 0.12),
                            AppTheme.aiCyan.withValues(alpha: 0.06),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppTheme.aiCyan.withValues(alpha: 0.2),
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.auto_awesome, size: 14, color: AppTheme.aiCyan),
                          const SizedBox(width: 8),
                          Expanded(
                            child: RichText(
                              text: TextSpan(
                                style: const TextStyle(fontSize: 11, height: 1.4),
                                children: [
                                  const TextSpan(
                                    text: 'AI Reason: ',
                                    style: TextStyle(
                                      color: AppTheme.aiCyan,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  TextSpan(
                                    text: matchReason,
                                    style: const TextStyle(color: AppTheme.textSecondary),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  if (isSelected) ...[
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        gradient: AppTheme.warmGradient,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.check_circle, color: Colors.white, size: 16),
                          SizedBox(width: 6),
                          Text(
                            'Selected for booking',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _metaChip(IconData icon, String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

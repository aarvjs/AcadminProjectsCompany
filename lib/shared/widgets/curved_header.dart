import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

/// Top blue header bar matching the reference screens (`Sign Up`, `My Courses`,
/// `Refer & Earn`, `My Rewards`, `Redeem Points`) with optional back button,
/// trailing widget, and subtle rounded bottom sheet transition.
class CurvedHeader extends StatelessWidget {
  final String title;
  final bool showBackButton;
  final VoidCallback? onBack;
  final Widget? trailing;

  const CurvedHeader({
    super.key,
    required this.title,
    this.showBackButton = true,
    this.onBack,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: AppColors.headerGradient,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 12, 14),
            child: Row(
              children: [
                if (showBackButton)
                  IconButton(
                    icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
                    onPressed: onBack ?? () => Navigator.of(context).maybePop(),
                    tooltip: 'Back',
                  )
                else
                  const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
                if (trailing != null) trailing!,
              ],
            ),
          ),
          Container(
            height: 16,
            decoration: const BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
            ),
          ),
        ],
      ),
    );
  }
}

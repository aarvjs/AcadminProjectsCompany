import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

/// Circular student profile avatar backed by the default academy student photo.
class StudentAvatar extends StatelessWidget {
  final double size;
  final Color borderColor;
  final double borderWidth;

  const StudentAvatar({
    super.key,
    this.size = 50,
    this.borderColor = AppColors.primary,
    this.borderWidth = 2,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(borderWidth > 0 ? 2 : 0),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white,
        border: borderWidth > 0
            ? Border.all(
                color: borderColor,
                width: borderWidth,
              )
            : null,
      ),
      child: ClipOval(
        child: Image.asset(
          'assets/images/default_student_avatar.png',
          width: size,
          height: size,
          fit: BoxFit.cover,
        ),
      ),
    );
  }
}

import 'package:cairn/core/theme/app_colors.dart';
import 'package:cairn/core/widgets/primary_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Final step of a flow (account created, password changed...).
/// The title and subtitle come from the page header, this is the icon + action.
class AuthSuccessView extends StatelessWidget {
  const AuthSuccessView({
    super.key,
    required this.message,
    required this.buttonLabel,
    required this.onPressed,
  });

  final String message;
  final String buttonLabel;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 56.r,
          height: 56.r,
          decoration: BoxDecoration(
            color: AppColors.bannerBg,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.bannerBorder),
          ),
          child: Icon(Icons.check_rounded, color: AppColors.primary, size: 30.r),
        ),
        SizedBox(height: 16.h),
        Text(
          message,
          style: TextStyle(
            fontSize: 13.sp,
            height: 1.5,
            color: AppColors.textSecondary,
          ),
        ),
        SizedBox(height: 24.h),
        PrimaryButton(label: buttonLabel, onPressed: onPressed),
      ],
    );
  }
}


import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class SignupFeedbackDialog extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color iconBackground;
  final String title;
  final String message;
  final String buttonText;
  final VoidCallback? onButtonPressed;
  final bool showButton;
  final bool isLoading;

  const SignupFeedbackDialog({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.iconBackground,
    required this.title,
    required this.message,
    this.buttonText = 'Continue',
    this.onButtonPressed,
    this.showButton = true,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFF6F49F6);

    return Dialog(
      backgroundColor: Colors.white,
      elevation: 0,
      insetPadding: EdgeInsets.symmetric(horizontal: 24.w),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 390.w,
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: 32.w,
            vertical: 32.h,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 68.w,
                height: 68.h,
                decoration: BoxDecoration(
                  color: iconBackground,
                  shape: BoxShape.circle,
                ),
                child: isLoading
                    ? Padding(
                        padding: EdgeInsets.all(21.r),
                        child: const CircularProgressIndicator(
                          strokeWidth: 3,
                          color: primaryColor,
                        ),
                      )
                    : Icon(
                        icon,
                        size: 34.sp,
                        color: iconColor,
                      ),
              ),

              SizedBox(height: 22.h),

              Text(
                title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 21.sp,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF202033),
                ),
              ),

              SizedBox(height: 10.h),

              Text(
                message,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14.sp,
                  height: 1.6,
                  color: const Color(0xFF77778A),
                ),
              ),

              if (showButton) ...[
                SizedBox(height: 26.h),

                SizedBox(
                  width: double.infinity,
                  height: 44.h,
                  child: ElevatedButton(
                    onPressed: onButtonPressed,
                    child: Text(
                      buttonText,
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

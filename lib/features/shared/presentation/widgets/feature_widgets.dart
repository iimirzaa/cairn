import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_colors.dart';

class FeaturePageHeader extends StatelessWidget {
 const FeaturePageHeader({super.key,required this.title,required this.subtitle,required this.action});
 final String title,subtitle; final Widget action;
 @override Widget build(BuildContext context)=>Row(children:[Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(title,style:TextStyle(fontSize:23.sp,fontWeight:FontWeight.w700,color:AppColors.textPrimary)),SizedBox(height:5.h),Text(subtitle,style:TextStyle(fontSize:11.sp,color:AppColors.textSecondary))])),action]);
}
class FeatureTextField extends StatelessWidget {
 const FeatureTextField({super.key,required this.controller,required this.label,this.hint,this.validator,this.keyboardType,this.readOnly=false,this.onTap,this.obscureText=false,this.serverError,this.onChanged,this.prefixText,this.inputFormatters});
 final TextEditingController controller; final String label; final String? hint; final String? Function(String?)? validator; final TextInputType? keyboardType; final bool readOnly,obscureText; final VoidCallback? onTap; final String? serverError; final ValueChanged<String>? onChanged; final String? prefixText; final List<TextInputFormatter>? inputFormatters;
 @override Widget build(BuildContext context)=>Padding(
   padding: EdgeInsets.only(bottom:12.h),
   child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
     Padding(
       padding: EdgeInsets.only(bottom:6.h, left:1.w),
       child: Text(label, style: TextStyle(fontSize:10.sp, fontWeight:FontWeight.w600, color:AppColors.textPrimary)),
     ),
     TextFormField(
       controller:controller, validator:validator, forceErrorText:serverError, onChanged:onChanged,
       inputFormatters:inputFormatters, keyboardType:keyboardType, readOnly:readOnly, onTap:onTap,
       obscureText:obscureText, style:TextStyle(fontSize:11.sp, color:AppColors.textPrimary),
       decoration:InputDecoration(
         labelText:null, floatingLabelBehavior:FloatingLabelBehavior.never,
         hintText:hint, prefixText:prefixText, isDense:true,
         border:OutlineInputBorder(borderRadius:BorderRadius.circular(8.r)),
         contentPadding:EdgeInsets.symmetric(horizontal:12.w,vertical:13.h),
       ),
     ),
   ]),
 );
}
class FeatureStatusChip extends StatelessWidget {
 const FeatureStatusChip({super.key,required this.label,required this.color}); final String label; final Color color;
 @override Widget build(BuildContext context)=>Container(padding:EdgeInsets.symmetric(horizontal:9.w,vertical:5.h),decoration:BoxDecoration(color:color.withValues(alpha:.10),borderRadius:BorderRadius.circular(20.r)),child:Text(label,style:TextStyle(color:color,fontSize:10.sp,fontWeight:FontWeight.w700)));
}
class FeatureError extends StatelessWidget { const FeatureError(this.message,{super.key,this.onRetry}); final String message; final VoidCallback? onRetry; @override Widget build(BuildContext context)=>Center(child:Column(mainAxisSize:MainAxisSize.min,children:[Text(message,textAlign:TextAlign.center),if(onRetry!=null)TextButton(onPressed:onRetry,child:const Text('Try again'))])); }

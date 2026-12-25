//for error message >> json
//هو موديل لاستقبال صيغة json عند رمي Exception

import 'package:my_first_app/core/api/end_points.dart';

class ErrorModel {
  //يجب ان تكون المتغيرات هنا على حسب رسالة الخطا الخاصة بالطلب
  final int status;
  final String errorMessage;

  new({required this.status, required this.errorMessage});
  factory ErrorModel.fromJson(Map<String,dynamic> jsonData){
    return ErrorModel(
      status: jsonData[ApiKey.status],
      errorMessage: jsonData[ApiKey.errorMessage]
    );
  }
}
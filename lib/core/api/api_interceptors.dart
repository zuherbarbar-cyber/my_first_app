import 'package:dio/dio.dart';
//هو مثل شرطي المرور الذي يراقب الطلبات ويمكنك ارسال اشياء مع الطلبات او الاخطاء
class ApiInterceptors extends Interceptor{
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
      options.headers[''];
       super.onRequest(options, handler);
  }
}
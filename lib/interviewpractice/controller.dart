import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:showit/interviewpractice/model.dart';

class ViewController extends GetxController
{
  Dio dio=Dio();
  RxBool isLoading=false.obs;
  RxString error="".obs;
  Future<List<Model>> apicallmethod()
  async {
    try {
      isLoading.value=true;
      final response = await dio.get(
          'https://jsonplaceholder.typicode.com/posts',
      options: Options(
          headers: {
            'Accept': 'application/json',
          },
      )
      );
      log("$response");
      if (response.statusCode == 200) {
        log("200 ${response.data}");

        return (response.data as List).map((e) => Model.fromJson(e)).toList();
      } else {
       error.value="check your code ";
       return [];
      }
    }catch(e)
    {
      log("error ${e}");

      error.value=e.toString();
      return [];
    }finally
        {
          isLoading.value=false;
        }
  }
}
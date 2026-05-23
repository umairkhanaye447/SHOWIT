import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showit/interviewpractice/model.dart';

import 'controller.dart';

class ViewPage extends StatelessWidget {
   ViewPage({super.key});
  final controller=Get.put(ViewController());
  @override
  Widget build(BuildContext context) {
    return Scaffold( 
      body: SafeArea(
        child:
      SizedBox(
        height: 400,
        width: 400,
        child: FutureBuilder(
            future: controller.apicallmethod(),
            builder: (c,snap){
              if(snap.connectionState==ConnectionState.waiting) {
                return Center(child: CircularProgressIndicator());
              }else if(!snap.hasData)
                {
                  return Text("empty");
                }

              return ListView.builder(
                  itemCount: snap.data?.length,
                  itemBuilder: (c,index){
                    return Text(snap.data![index].body!);
                  });
            }),
      ),),
    );
  }
}

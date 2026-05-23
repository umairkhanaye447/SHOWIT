import 'package:flutter/material.dart';

class CircleBackArrow extends StatelessWidget {
  final IconData icon;
  final Color? color;
  final VoidCallback callback;
  const CircleBackArrow({required this.icon,this.color,super.key, required this.callback});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: callback,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
            shape: BoxShape.circle,
            // boxShadow: [
            //   BoxShadow(
            //     color: Colors.black.withOpacity(0.05),
            //     blurRadius: 1,
            //     spreadRadius: 1,
            //     offset: const Offset(0, 1),
            //   )
            // ],
            color: color==null?Colors.transparent:Color(0xffE1E1E1)
        ),
        child: Icon(icon, size: 18,color: color,),
      ),
    ) ;
  }
}

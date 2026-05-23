import 'package:flutter/material.dart';

class OutlinedBtn extends StatelessWidget {
  final String text;
  const OutlinedBtn(this.text,{super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding:
      const EdgeInsets.symmetric(horizontal: 25, vertical: 10),
      decoration: BoxDecoration(
        border: Border.all(color:Color(0xff30D7EB)),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Text(
        text,
        style: theme.textTheme.bodySmall?.copyWith(
      fontWeight: FontWeight.bold,

      ),
      ),
    );
  }
}

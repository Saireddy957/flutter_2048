import 'package:flutter/material.dart';

import '../const/colors.dart';

class ThemedBackground extends StatelessWidget {
  const ThemedBackground({super.key, this.child});

  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: backgroundColor,
      ),
      child: child,
    );
  }
}


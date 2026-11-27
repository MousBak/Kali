import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:kali_app/core/theme/kali_theme.dart';

class MobileFrameWrapper extends StatelessWidget {
  final Widget child;

  const MobileFrameWrapper({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // If width is greater than mobile breakpoint, constrain it.
        if (constraints.maxWidth > 480) {
          return Container(
            color: const Color(0xFF000000), // Desktop background
            alignment: Alignment.center,
            child: ClipRect(
              child: Container(
                constraints: const BoxConstraints(maxWidth: 390), // Target iPhone 14 width
                height: constraints.maxHeight,
                decoration: BoxDecoration(
                  color: KaliColors.background(DualMode.dark),
                  boxShadow: [
                     BoxShadow(
                      color: Colors.white.withOpacity(0.1),
                      blurRadius: 20,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: child,
              ),
            ),
          );
        }
        // On mobile, just return child
        return child;
      },
    );
  }
}

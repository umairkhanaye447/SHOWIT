
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:showit/presentation/modules/splash/widgets/liquid_clipper.dart';
import 'splash_controller.dart';

class SplashView extends GetView<SplashController> {
  const SplashView({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: Colors.white,
      body: AnimatedBuilder(
        animation: controller.animationController,
        builder: (context, child) {
          double progress = controller.animationController.value;

          return Stack(
            children: [

              /// Back Liquid
              ClipPath(
                clipper: LiquidClipper(progress, offset: 50),
                child: Container(
                  height: size.height,
                  width: size.width,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFFB31278), Color(0xFF6B0F9C)],
                      begin: Alignment.bottomLeft,
                      end: Alignment.topRight,
                    ),
                  ),
                ),
              ),

              /// Front Liquid
              ClipPath(
                clipper: LiquidClipper(progress, offset: 0),
                child: Container(
                  height: size.height,
                  width: size.width,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFFE81D82), Color(0xFFC50CAA)],
                      begin: Alignment.bottomLeft,
                      end: Alignment.topRight,
                    ),
                  ),
                ),
              ),

              /// Logo
              Center(
                child: Opacity(
                  opacity: progress,
                  child: Transform.scale(
                    scale: 0.85 + (0.15 * progress),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: progress > 0.5
                            ? Colors.white
                            : Colors.transparent,
                        boxShadow: progress > 0.5
                            ? [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.15),
                            blurRadius: 25,
                            spreadRadius: 5,
                          )
                        ]
                            : [],
                      ),
                      child: Image.asset(
                        'assets/images/logo.png',
                        width: 90,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}



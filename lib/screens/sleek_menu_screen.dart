import 'dart:ui';
import 'package:flutter/material.dart';
import '../components/angled_line_painter.dart';
import '../components/glass_tooltip.dart';
import '../components/pulsing_dot.dart';
import '../models/food_ingredient.dart';
import '../models/meal.dart';
import '../models/sample_data.dart';
import '../utils/app_colors.dart';

class SleekMenuScreen extends StatefulWidget {
  const SleekMenuScreen({super.key});

  @override
  State<SleekMenuScreen> createState() => SleekMenuScreenState();
}

class SleekMenuScreenState extends State<SleekMenuScreen>
    with TickerProviderStateMixin {
  final PageController pageController = PageController();
  int currentMealIndex = 0;
  FoodIngredient? activeIngredient;

  final TransformationController transformController =
      TransformationController();
  AnimationController? animationController;
  Animation<Matrix4>? animation;

  @override
  void dispose() {
    pageController.dispose();
    transformController.dispose();
    animationController?.dispose();
    super.dispose();
  }

  void onPageChanged(int index) {
    setState(() {
      currentMealIndex = index;
      activeIngredient = null;
    });
    resetZoom();
  }

  void resetZoom() {
    animationController?.stop();
    transformController.value = Matrix4.identity();
  }

  void onIngredientTapped(FoodIngredient ingredient, Size size) {
    if (activeIngredient == ingredient) {
      unfocus();
      return;
    }

    setState(() {
      activeIngredient = ingredient;
    });

    final double targetScale = 1.6;
    final double imageAreaHeight = size.height * 0.55;

    final double targetX =
        -(ingredient.dotPosition.dx * size.width * targetScale) +
        (size.width / 2);
    final double targetY =
        -(ingredient.dotPosition.dy * imageAreaHeight * targetScale) +
        (imageAreaHeight / 2) -
        60;

    final Matrix4 targetMatrix = Matrix4.identity()
      ..translate(targetX, targetY)
      ..scale(targetScale);

    animateToMatrix(targetMatrix);
  }

  void unfocus() {
    if (activeIngredient != null) {
      setState(() {
        activeIngredient = null;
      });
      animateToMatrix(Matrix4.identity());
    }
  }

  void animateToMatrix(Matrix4 target) {
    animationController?.dispose();
    animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );

    animation = Matrix4Tween(begin: transformController.value, end: target)
        .animate(
          CurvedAnimation(
            parent: animationController!,
            curve: Curves.easeOutCubic,
          ),
        );

    animation!.addListener(() {
      transformController.value = animation!.value;
    });

    animationController!.forward();
  }

  @override
  Widget build(BuildContext context) {
    final Size size = MediaQuery.of(context).size;
    final Meal currentMeal = meals[currentMealIndex];
    final double imageAreaHeight = size.height * 0.55;

    return Scaffold(
      body: Column(
        children: [
          Expanded(
            flex: 6,
            child: ClipRRect(
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(50),
                bottomRight: Radius.circular(50),
              ),
              child: Stack(
                children: [
                  PageView.builder(
                    controller: pageController,
                    onPageChanged: onPageChanged,
                    itemCount: meals.length,
                    itemBuilder: (context, index) {
                      final meal = meals[index];
                      return InteractiveViewer(
                        transformationController: index == currentMealIndex
                            ? transformController
                            : null,
                        panEnabled: true,
                        scaleEnabled: true,
                        minScale: 1.0,
                        maxScale: 3.0,
                        onInteractionStart: (_) => unfocus(),
                        child: Stack(
                          children: [
                            Positioned.fill(
                              child: GestureDetector(
                                onTap: unfocus,
                                child: Image.asset(
                                  meal.imagePath,
                                  fit: BoxFit.cover,
                                  alignment: Alignment.center,
                                ),
                              ),
                            ),
                            ...meal.ingredients.map((ingredient) {
                              final bool isActive =
                                  activeIngredient == ingredient;
                              return Positioned(
                                left:
                                    ingredient.dotPosition.dx * size.width - 15,
                                top:
                                    ingredient.dotPosition.dy *
                                        imageAreaHeight -
                                    15,
                                child: GestureDetector(
                                  onTap: () =>
                                      onIngredientTapped(ingredient, size),
                                  child: PulsingDot(isActive: isActive),
                                ),
                              );
                            }),
                          ],
                        ),
                      );
                    },
                  ),
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    child: Container(
                      height: 100,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.black.withOpacity(0.4),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 50,
                    left: 20,
                    right: 20,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        if (currentMealIndex > 0)
                          IconButton(
                            icon: const Icon(Icons.arrow_back_ios),
                            color: Colors.white70,
                            onPressed: () => pageController.previousPage(
                              duration: const Duration(milliseconds: 300),
                              curve: Curves.easeOut,
                            ),
                          )
                        else
                          const SizedBox(width: 48),
                        Text(
                          '${currentMealIndex + 1} / ${meals.length}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.arrow_forward_ios),
                          color: currentMealIndex < meals.length - 1
                              ? Colors.white70
                              : Colors.white30,
                          onPressed: () {
                            if (currentMealIndex < meals.length - 1) {
                              pageController.nextPage(
                                duration: const Duration(milliseconds: 300),
                                curve: Curves.easeOut,
                              );
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                  if (activeIngredient != null)
                    IgnorePointer(
                      child: AnimatedBuilder(
                        animation: transformController,
                        builder: (context, child) {
                          final Offset localDot = Offset(
                            activeIngredient!.dotPosition.dx * size.width,
                            activeIngredient!.dotPosition.dy * imageAreaHeight,
                          );
                          final Offset screenDot = MatrixUtils.transformPoint(
                            transformController.value,
                            localDot,
                          );

                          const double tooltipWidth = 260.0;
                          const double tooltipHeight = 110.0;
                          final double tooltipLeft =
                              (size.width - tooltipWidth) / 2;
                          final double tooltipTop =
                              imageAreaHeight - tooltipHeight - 30;

                          final Offset tooltipAnchor = Offset(
                            size.width / 2,
                            tooltipTop,
                          );

                          return Stack(
                            children: [
                              Positioned.fill(
                                child: CustomPaint(
                                  painter: AngledLinePainter(
                                    startPixel: screenDot,
                                    endPixel: tooltipAnchor,
                                  ),
                                ),
                              ),
                              Positioned(
                                left: tooltipLeft,
                                top: tooltipTop,
                                child: SizedBox(
                                  width: tooltipWidth,
                                  child: GlassTooltip(
                                    ingredient: activeIngredient!,
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                ],
              ),
            ),
          ),
          Expanded(
            flex: 5,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(meals.length, (index) {
                      bool isSelected = currentMealIndex == index;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: isSelected ? 24 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.darkCharcoal
                              : Colors.grey.shade400,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.salmon.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          currentMeal.calories,
                          style: const TextStyle(
                            color: AppColors.salmon,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Text(
                        currentMeal.price,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: AppColors.teal,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: Text(
                      currentMeal.name,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: Colors.black87,
                        height: 1.2,
                        letterSpacing: -0.5,
                      ),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: currentMeal.ingredients.map((ing) {
                        return Container(
                          margin: const EdgeInsets.only(right: 8, bottom: 16),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey.shade300),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            ing.name,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.black54,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  Container(
                    height: 60,
                    decoration: BoxDecoration(
                      color: AppColors.darkCharcoal,
                      borderRadius: BorderRadius.circular(30),
                    ),
                    padding: const EdgeInsets.only(left: 32, right: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          "Add to Order",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Container(
                          height: 46,
                          width: 46,
                          decoration: const BoxDecoration(
                            color: AppColors.blueGrey,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.shopping_bag_outlined,
                            color: Colors.white,
                            size: 22,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
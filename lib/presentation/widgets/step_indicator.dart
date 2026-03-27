import 'package:flutter/material.dart';

class StepIndicator extends StatelessWidget {
  final int totalSteps;
  final int currentStep;

  const StepIndicator({
    super.key,
    required this.totalSteps,
    required this.currentStep,
  });

  @override
  Widget build(BuildContext context) {
    List<Widget> children = [];
    
    for (int i = 1; i <= totalSteps; i++) {
      final isCompletedOrCurrent = i <= currentStep;
      
      children.add(
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isCompletedOrCurrent ? const Color(0xFFD4A017) : null,
            border: isCompletedOrCurrent ? null : Border.all(color: Colors.white.withValues(alpha: 0.4)),
            boxShadow: isCompletedOrCurrent ? [
              BoxShadow(
                color: const Color(0xFFD4A017).withValues(alpha: 0.4),
                blurRadius: 8,
                spreadRadius: 2,
              )
            ] : null,
          ),
        )
      );

      if (i < totalSteps) {
        final isLineCompleted = i < currentStep;
        children.add(
          Container(
            width: 32,
            height: 2,
            margin: const EdgeInsets.symmetric(horizontal: 4),
            color: isLineCompleted ? const Color(0xFFD4A017) : Colors.white.withValues(alpha: 0.2),
          )
        );
      }
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: children,
    );
  }
}

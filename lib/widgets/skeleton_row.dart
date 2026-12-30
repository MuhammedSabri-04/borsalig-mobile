// P03 – İskelet liste satırı
import 'package:borsalig_mobile/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

/// Liste yüklenirken satırın yerini tutan gri kutular.
class SkeletonRow extends StatelessWidget {
  const SkeletonRow({super.key});

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: Theme.of(context).colorScheme.outlineVariant,
          ),
        ),
      ),
      child: const Row(
        children: [
          _Box(width: 62, height: 18),
          SizedBox(width: 20),
          Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: FractionallySizedBox(
                widthFactor: 0.6,
                child: _Box(height: 14),
              ),
            ),
          ),
          SizedBox(width: 20),
          _Box(width: 56, height: 18),
        ],
      ),
    ),
  );
}

class _Box extends StatelessWidget {
  const _Box({this.width, required this.height});

  final double? width;
  final double height;

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    height: height,
    decoration: BoxDecoration(
      color: AppColors.of(context).skeleton,
      borderRadius: BorderRadius.circular(3),
    ),
  );
}

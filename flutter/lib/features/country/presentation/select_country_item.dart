import 'package:flutter/material.dart';
import 'package:taletime/core/presentation/theme/theme.dart';
import 'package:taletime/features/country/domain/entities/country.dart';

class CountryRowItem extends StatelessWidget {
  const CountryRowItem({
    required this.country,
    this.isSelected = false,
    this.onTap,
    super.key,
  });

  final Country country;
  final bool isSelected;
  final void Function(Country)? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap != null ? () => onTap!(country) : null,
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: 56,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? AppColors.textBlack : AppColors.borderPrimary,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              Icons.flag,
              size: 24,
              color: AppColors.text,
            ),
            const SizedBox(width: 12),
            Text(
              country.name,
              style: TextStyle(
                color: isSelected ? AppColors.textBlack : AppColors.text,
                fontSize: 16,
                height: 1.5,
                fontWeight: FontWeight.w500,
              ),
            ),
            const Spacer(),
            Visibility(
              visible: isSelected,
              child: Icon(Icons.check, size: 20, color: AppColors.textBlack),
            ),
          ],
        ),
      ),
    );
  }
}

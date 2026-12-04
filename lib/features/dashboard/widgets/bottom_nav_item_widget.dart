import 'package:flutter/material.dart';

class BottomNavItemWidget extends StatelessWidget {
  final IconData iconData;
  final String label;
  final VoidCallback? onTap;
  final bool isSelected;
  const BottomNavItemWidget({super.key, required this.iconData, required this.label, this.onTap, this.isSelected = false});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Semantics(selected: isSelected, child: IconButton(
        tooltip: label,
        icon: Icon(iconData, color: isSelected ? Theme.of(context).primaryColor : Colors.grey, size: 25),
        onPressed: onTap,
      )),
    );
  }
}

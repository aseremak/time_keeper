import 'package:flutter/material.dart';
import '../models/app_info.dart';

class AppIcon extends StatelessWidget {
  final AppInfo app;

  const AppIcon({super.key, required this.app});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        border: app.isBlocked ? Border.all(color: Colors.red, width: 2) : null,
      ),
      child: ClipOval(
        child: app.iconData != null
            ? Image.memory(
                app.iconData!,
                width: 48,
                height: 48,
                fit: BoxFit.cover,
              )
            : Container(
                color: app.isBlocked ? Colors.red : Colors.blue,
                child: const Icon(Icons.apps, color: Colors.white),
              ),
      ),
    );
  }
}

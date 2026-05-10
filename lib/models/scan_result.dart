import 'package:flutter/material.dart';

class ScanResult {
  final String title;
  final String description;
  final String dangerLevel;
  final String advice;
  final IconData icon;
  final Color iconColor;

  ScanResult({
    required this.title,
    required this.description,
    required this.dangerLevel,
    required this.advice,
    required this.icon,
    this.iconColor = Colors.amber,
  });
}

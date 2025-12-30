import 'package:flutter/material.dart';

class AppConstants {
  static const Color primaryColor = Color(0xFFBD0095);
  static const Color secondaryColor = Color(0xFFF8E6F3);
  static const Color accentColor = Color(0xFFFFB84D);
  static const Color backgroundColor = Color(0xFFFAFAFA);
  static const Color surfaceColor = Colors.white;
  static const Color textColor = Color(0xFF2D3748);
  static const Color subtitleColor = Color(0xFF718096);
  static const Color errorColor = Color(0xFFE53E3E);
  static const Color successColor = Color(0xFF38A169);
  
  static const String appName = 'PetM';
  static const String tagline = 'Made With BrainBox';
  
  static const double borderRadius = 12.0;
  static const double spacing = 16.0;
  static const double paddingSmall = 8.0;
  static const double paddingMedium = 16.0;
  static const double paddingLarge = 24.0;
  
  static const List<String> onboardingTitles = [
    'Welcome to PetM',
    'Track Daily Tasks',
    'Manage Appointments',
    'Keep Pets Happy'
  ];
  
  static const List<String> onboardingDescriptions = [
    'Your ultimate companion for pet care management with a fun and playful interface.',
    'Create checklists for feeding, walking, and grooming with charming hand-drawn checkmarks.',
    'Never miss vet appointments with our paw print reminder cards.',
    'Keep your furry friends healthy and happy with organized care tracking.'
  ];
  
  static const List<String> taskTypes = [
    'Feeding',
    'Walking', 
    'Grooming',
    'Medicine',
    'Training',
    'Playing',
    'Other'
  ];
  
  static const List<String> repeatFrequencies = [
    'Never',
    'Daily',
    'Weekly', 
    'Monthly',
    'Custom'
  ];
  
  static const List<String> petSpecies = [
    'Dog',
    'Cat',
    'Bird',
    'Fish',
    'Rabbit',
    'Hamster',
    'Other'
  ];
}
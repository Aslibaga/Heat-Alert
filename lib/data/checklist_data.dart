import 'package:flutter/material.dart';

class ChecklistItem {
  final String id; // must be unique, it's used for saving
  final String text;

  const ChecklistItem(this.id, this.text);
}

class ChecklistSection {
  final String title;
  final IconData icon;
  final Color color;
  final List<ChecklistItem> items;

  const ChecklistSection(this.title, this.icon, this.color, this.items);
}

const List<ChecklistSection> checklistSections = [
  ChecklistSection('Water', Icons.water_drop, Colors.blue, [
    ChecklistItem('water_store', 'Store at least 3 days of drinking water'),
    ChecklistItem('water_backup', 'Identify a backup water source'),
    ChecklistItem('water_containers', 'Clean and cover your water containers'),
    ChecklistItem('water_rain', 'Prepare containers to collect rainwater'),
  ]),
  ChecklistSection('Food', Icons.kitchen, Colors.brown, [
    ChecklistItem('food_stock', 'Stock at least 3 days of non-perishable food'),
    ChecklistItem('food_airtight', 'Keep dry food in airtight containers'),
    ChecklistItem(
      'food_expiry',
      'Check expiry dates of canned and packed food',
    ),
  ]),
  ChecklistSection('Health', Icons.medical_services, Colors.red, [
    ChecklistItem(
      'health_kit',
      'Prepare a first aid kit and regular medicines',
    ),
    ChecklistItem('health_signs', 'Learn the warning signs of heat illness'),
    ChecklistItem(
      'health_cooling',
      'Prepare ways to stay cool (fans, shade, light clothes)',
    ),
  ]),
  ChecklistSection('Home & Farm', Icons.grass, Colors.green, [
    ChecklistItem('home_leaks', 'Fix leaking faucets and pipes'),
    ChecklistItem(
      'home_crops',
      'Plant drought-tolerant crops or use mulch (if you grow food)',
    ),
  ]),
  ChecklistSection('Safety', Icons.shield, Colors.deepPurple, [
    ChecklistItem('safety_hotlines', 'Save emergency hotlines in your phone'),
    ChecklistItem('safety_plan', 'Make a family emergency plan'),
    ChecklistItem(
      'safety_power',
      'Charge power banks and prepare a flashlight',
    ),
    ChecklistItem(
      'safety_advisories',
      'Follow PAGASA and local government advisories',
    ),
  ]),
];

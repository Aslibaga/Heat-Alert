import 'package:flutter/material.dart';

class ReadinessQuestion {
  final String category;
  final IconData icon;
  final String text;
  final String suggestion;

  const ReadinessQuestion(this.category, this.icon, this.text, this.suggestion);
}

const List<ReadinessQuestion> readinessQuestions = [
  // WATER
  ReadinessQuestion(
    'Water',
    Icons.water_drop,
    'Do you have at least 3 days of clean drinking water stored?',
    'Store drinking water in clean, covered containers. A common guideline is about 4 liters per person per day. Refill and check the containers every few weeks.',
  ),
  ReadinessQuestion(
    'Water',
    Icons.water_drop,
    'Do you have a backup water source besides your main supply (well, spring, rainwater, or a nearby refilling station)?',
    'Find at least one alternative: set up a rain barrel, ask neighbors about a nearby well or spring, or locate the closest water refilling station. Ask your barangay about water truck schedules. Always boil water from alternative sources.',
  ),
  ReadinessQuestion(
    'Water',
    Icons.water_drop,
    'Do you know how to make water safe to drink (filtering and boiling)?',
    'Let muddy water settle, filter it through a clean cloth, then boil at a rolling boil for at least 1 minute. Open the Filter Water guide in this app for the steps.',
  ),
  ReadinessQuestion(
    'Water',
    Icons.water_drop,
    'Do you fix leaks and reuse water at home (e.g. laundry rinse water for flushing or cleaning)?',
    'Repair dripping faucets and pipes, and keep a bucket for reusable rinse water. Open the Conserve Water guide in this app for more ideas.',
  ),

  // FOOD
  ReadinessQuestion(
    'Food',
    Icons.kitchen,
    'Do you have at least 3 days of food that does not need refrigeration?',
    'Stock rice, canned goods, noodles, dried fish, and biscuits. Use the oldest stock first and replace it with new ones.',
  ),
  ReadinessQuestion(
    'Food',
    Icons.kitchen,
    'Are your dry foods kept in airtight containers in a cool, dry place?',
    'Move rice, beans, and flour into sealed containers and keep them away from sunlight and moisture. Open the Food Storage guide in this app for more tips.',
  ),

  // HEALTH
  ReadinessQuestion(
    'Health',
    Icons.medical_services,
    'Do you have a basic first aid kit and your regular medicines in stock?',
    'Prepare bandages, antiseptic, and oral rehydration salts, plus any regular medicines your family needs. Ask your health center or pharmacist what else to include.',
  ),
  ReadinessQuestion(
    'Health',
    Icons.medical_services,
    'Do you know the warning signs of heat exhaustion and heatstroke?',
    'Heat exhaustion can show as dizziness, headache, nausea, and heavy sweating. Move the person to shade and give water. If someone is confused, faints, or stops sweating, call emergency services right away.',
  ),
  ReadinessQuestion(
    'Health',
    Icons.medical_services,
    'Do you have ways to stay cool at home and avoid going out during the hottest hours (10 AM to 4 PM)?',
    'Use fans, open windows for airflow, wear light clothes, and stay in the shade. Schedule errands and outdoor work for early morning or late afternoon.',
  ),

  // SAFETY
  ReadinessQuestion(
    'Safety',
    Icons.shield,
    'Do you follow PAGASA or local government advisories (TV, radio, or this app)?',
    'Check this app\'s Live Weather and News sections, and follow PAGASA and your local government\'s official pages for advisories.',
  ),
  ReadinessQuestion(
    'Safety',
    Icons.shield,
    'Are your emergency hotlines saved in your phone and written down?',
    'Save the numbers for your MDRRMO, police, ambulance, and fire station, and keep a paper copy at home. Open Emergency Hotlines in this app.',
  ),
  ReadinessQuestion(
    'Safety',
    Icons.shield,
    'Does your household have an emergency plan (who to contact, where to go)?',
    'Agree on a contact person, a meeting place, and who is responsible for water, food, and medicines. Write it down and share it with everyone at home.',
  ),
];

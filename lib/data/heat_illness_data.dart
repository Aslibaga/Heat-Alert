import 'package:flutter/material.dart';

class HeatLevel {
  final String name;
  final String severity;
  final IconData icon;
  final Color color;
  final String summary;
  final List<String> signs;
  final List<String> steps;
  final List<String> getHelp;

  const HeatLevel(
    this.name,
    this.severity,
    this.icon,
    this.color,
    this.summary,
    this.signs,
    this.steps,
    this.getHelp,
  );
}

const List<HeatLevel> heatLevels = [
  HeatLevel(
    'Heat cramps',
    'Mild',
    Icons.sports_gymnastics,
    Colors.amber,
    'Often the first warning that the body is losing too much water and salt from heavy sweating. It can lead to heat exhaustion if ignored.',
    [
      'Painful muscle cramps or spasms, usually in the legs, arms, or stomach',
      'Heavy sweating',
    ],
    [
      'Stop the activity and rest in a cool, shaded place.',
      'Gently stretch or massage the cramped muscle, or press on it firmly.',
      'Drink small sips of cool water.',
      'Do not go back to heavy activity until the cramps are gone, and wait a few hours before doing so.',
    ],
    [
      'The cramps last longer than 1 hour',
      'The person has heart problems or is on a low-salt diet',
    ],
  ),
  HeatLevel(
    'Heat exhaustion',
    'Moderate',
    Icons.thermostat,
    Colors.deepOrange,
    'The body is overheating after losing too much water and salt through sweat. It needs quick action, because it can turn into heatstroke.',
    [
      'Heavy sweating',
      'Cold, pale, and clammy skin',
      'Fast, weak pulse',
      'Nausea or vomiting',
      'Muscle cramps',
      'Tiredness or weakness',
      'Dizziness and headache',
      'Fainting',
    ],
    [
      'Move the person to a cooler place, out of the sun.',
      'Loosen or remove extra clothing.',
      'Cool the body with cold, wet cloths or a cool bath or shower.',
      'Give small sips of water if the person is awake and able to swallow.',
      'Stay with the person and keep watching them.',
    ],
    [
      'The person is vomiting',
      'Symptoms get worse',
      'Symptoms last longer than 1 hour',
      'Confusion, fainting, or very hot skin appears (treat this as heatstroke)',
    ],
  ),
  HeatLevel(
    'Heatstroke',
    'Severe - emergency',
    Icons.emergency,
    Colors.red,
    'The most serious heat illness. The body can no longer cool itself, and body temperature can climb very high within minutes. Without emergency treatment it can cause permanent damage or death.',
    [
      'Very high body temperature (around 39.5°C or higher)',
      'Confusion, slurred speech, or acting strangely',
      'Hot, red skin that may feel dry or damp',
      'Fast, strong pulse',
      'Throbbing headache, nausea, and dizziness',
      'Fainting or loss of consciousness',
      'Seizures',
    ],
    [
      'Call 911 or your local emergency number right away. Do not wait.',
      'Move the person to a shaded or air-conditioned place and stay with them.',
      'Remove outer clothing.',
      'Cool the body quickly with cool, wet cloths or a cool bath, and put cold packs or cold wet cloths on the neck, armpits, and groin.',
      'Do not give the person anything to drink.',
      'Keep cooling until emergency help arrives.',
    ],
    ['Always. Heatstroke is a medical emergency.'],
  ),
];

const List<String> heatRiskGroups = [
  'Babies and young children',
  'Older adults',
  'Pregnant women',
  'People with heart disease, diabetes, or other long-term illness',
  'Farmers, outdoor workers, and athletes',
  'People taking certain medicines or drinking alcohol',
  'Anyone who is not used to the heat yet',
];

const List<String> heatPrevention = [
  'Drink water regularly, even if you are not thirsty.',
  'Avoid being outside during the hottest hours (about 10 AM to 4 PM) when you can.',
  'Wear light, loose clothing and a hat, or use an umbrella.',
  'Rest often in the shade or a cool place.',
  'Never leave a child, an older person, or a pet inside a parked vehicle.',
  'Check on neighbors, older relatives, and young children on hot days.',
  'Limit alcohol on hot days.',
  'Watch the heat level in the Live Weather screen and follow PAGASA heat index advisories.',
];

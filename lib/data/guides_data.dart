import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class GuideSection {
  final String heading;
  final List<String> points;

  const GuideSection(this.heading, this.points);
}

class Guide {
  final String title;
  final IconData icon;
  final Color color;
  final List<GuideSection> sections;
  final String introduction;
  final String reminder;

  const Guide(
    this.title,
    this.icon,
    this.color,
    this.sections, {
    required this.introduction,
    required this.reminder,
  });
}

const List<Guide> guides = [
  Guide(
    'Conserve Water',
    Icons.water_drop,
    AppColors.secondary,
    [
      GuideSection('At home', [
        'Turn off the faucet while brushing, shaving, or soaping.',
        'Fix leaking faucets and pipes right away.',
        'Take shorter baths and use a dipper (tabo) instead of a shower.',
        'Wash dishes and clothes in full loads only.',
      ]),
      GuideSection('Reuse water', [
        'Use rinse water from laundry to flush the toilet or clean floors.',
        'Collect rainwater in drums or buckets.',
        'Water plants in the early morning or evening to reduce evaporation.',
      ]),
    ],
    introduction: 'Small daily habits can protect your household water supply during dry periods.',
    reminder: 'Keep drinking water clean and follow your local water provider\'s conservation advisories.',
  ),
  Guide(
    'Filter Water',
    Icons.filter_alt,
    AppColors.primary,
    [
      GuideSection('Make water safe to drink', [
        'Let muddy water settle, then pour the clearer water through a clean cloth.',
        'Boil the water at a rolling boil for at least 1 minute.',
        'Let it cool and store it in a clean, covered container.',
      ]),
      GuideSection('Important', [
        'Cloth or sand filters only remove dirt. They do NOT kill germs, so always boil after filtering.',
        'Use safe, clean containers for storage and avoid dipping hands in.',
      ]),
    ],
    introduction: 'If water looks cloudy, remove visible dirt first, then make it safe to drink.',
    reminder: 'Filtering alone does not kill germs. Boil water or follow official treatment guidance before drinking.',
  ),
  Guide(
    'Dry Season Crops',
    Icons.grass,
    AppColors.secondary,
    [
      GuideSection('Drought-tolerant crops', [
        'Sweet potato (kamote)',
        'Cassava (kamoteng kahoy)',
        'Corn (mais)',
        'Mung beans (monggo)',
        'Peanuts (mani)',
        'Okra, eggplant (talong), and squash (kalabasa)',
      ]),
      GuideSection('Farming tips', [
        'Use mulch (dried leaves or rice straw) to keep soil moist.',
        'Water at the roots, early morning or late afternoon.',
        'Plant early-maturing varieties when possible.',
      ]),
    ],
    introduction: 'Choose crops suited to limited rainfall and protect soil moisture to support a more resilient harvest.',
    reminder: 'Crop suitability varies by location. Ask your Municipal Agriculture Office about local planting advice.',
  ),
  Guide(
    'Food Storage',
    Icons.kitchen,
    AppColors.primary,
    [
      GuideSection('Dry goods', [
        'Keep rice, beans, and flour in airtight containers.',
        'Store in a cool, dry place away from sunlight.',
        'Use older stock first and newer stock later.',
      ]),
      GuideSection('Fresh and cooked food', [
        'Refrigerate leftovers within 2 hours of cooking.',
        'Do not leave cooked food out in hot weather.',
        'Dry, smoke, or salt fish and meat to make them last longer.',
        'Check canned goods for dents, bulges, and expiry dates.',
      ]),
    ],
    introduction: 'Store food carefully to reduce spoilage and make household supplies last longer in hot weather.',
    reminder:
        'When in doubt, throw it out. Do not taste food that may be spoiled.',
  ),
  Guide(
    'Before / During / After',
    Icons.checklist,
    AppColors.secondary,
    [
      GuideSection('Before El Niño', [
        'Store clean drinking water and check your water sources.',
        'Repair leaks and prepare containers for rainwater.',
        'Plant drought-tolerant crops and stock up on food.',
        'Follow PAGASA and local government advisories.',
      ]),
      GuideSection('During El Niño', [
        'Use water carefully and prioritize drinking and cooking.',
        'Avoid going outside from 10 AM to 4 PM when it is hottest.',
        'Drink water often, even if you are not thirsty.',
        'Watch for heat exhaustion: dizziness, headache, heavy sweating.',
        'Do not burn dry grass or trash. Fires spread easily.',
      ]),
      GuideSection('After El Niño', [
        'Check water sources for contamination before drinking.',
        'Replant and repair damaged crops and farm areas.',
        'Restock food and water supplies.',
        'Review what worked and what did not for next time.',
      ]),
    ],
    introduction: 'A simple plan helps your household prepare for dry conditions, stay safer during them, and recover afterward.',
    reminder: 'Follow current PAGASA and local government advisories, especially for heat and water safety.',
  ),
];

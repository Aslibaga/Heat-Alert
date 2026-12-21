import 'package:flutter/material.dart';

class Crop {
  final String name;
  final String localName;
  final IconData icon;
  final String water;
  final String harvest;
  final String sun;
  final List<String> steps;
  final List<String> tips;

  const Crop(
    this.name,
    this.localName,
    this.icon,
    this.water,
    this.harvest,
    this.sun,
    this.steps,
    this.tips,
  );
}

const List<Crop> crops = [
  Crop(
    'Sweet potato',
    'Kamote',
    Icons.spa,
    'Low',
    'About 3-4 months',
    'Full sun',
    [
      'Loosen the soil and form mounds or ridges.',
      'Cut healthy vine tips about 25-30 cm long.',
      'Plant the cuttings with 2-3 nodes buried and the leaves above the soil.',
      'Water lightly right after planting, then every few days for the first 1-2 weeks.',
      'Weed regularly. Harvest when the lower leaves turn yellow.',
    ],
    [
      'Cover the soil around the vines with mulch to keep it moist.',
      'Avoid waterlogged soil, since the roots can rot.',
    ],
  ),
  Crop(
    'Cassava',
    'Kamoteng kahoy',
    Icons.park,
    'Low',
    'About 8-12 months',
    'Full sun',
    [
      'Clear and loosen the soil.',
      'Cut mature, healthy stems into pieces about 20-25 cm long with several nodes.',
      'Plant the stem pieces upright or slanted, with most of the piece in the soil.',
      'Water at planting if the soil is dry.',
      'Weed during the first 2-3 months while the plants are young.',
    ],
    [
      'It handles dry spells well once established.',
      'Never eat cassava raw. Always cook it thoroughly.',
    ],
  ),
  Crop(
    'Corn',
    'Mais',
    Icons.agriculture,
    'Medium',
    'About 3-4 months (varies by variety)',
    'Full sun',
    [
      'Prepare loose, weed-free soil.',
      'Plant 2-3 seeds per hole, about 3-5 cm deep.',
      'Thin to the strongest seedling once they are a few centimeters tall.',
      'Water when the top soil is dry, especially when the plants flower.',
      'Add compost around the plants and keep weeds down.',
    ],
    [
      'Water is most important during flowering.',
      'Mulch to reduce evaporation.',
    ],
  ),
  Crop(
    'Mung bean',
    'Monggo',
    Icons.grain,
    'Low',
    'About 60-70 days',
    'Full sun',
    [
      'Loosen the soil and make shallow rows.',
      'Sow the seeds about 2-3 cm deep.',
      'Water lightly after sowing.',
      'Thin out crowded seedlings.',
      'Pick the pods when they are mature and dry. Pick them as they ripen.',
    ],
    ['Avoid waterlogged soil.', 'It is a good crop to rotate with corn.'],
  ),
  Crop(
    'Peanut',
    'Mani',
    Icons.grass,
    'Low to medium',
    'About 3-4 months',
    'Full sun',
    [
      'Choose loose, sandy soil. Avoid heavy clay.',
      'Plant shelled seeds about 3-5 cm deep.',
      'Water lightly and keep the soil slightly moist.',
      'When flowers appear, pile loose soil around the base of the plants.',
      'Harvest when the leaves turn yellow, then dry the nuts well.',
    ],
    [
      'Loose soil helps the nuts form underground.',
      'Dry the harvest well before storing.',
    ],
  ),
  Crop(
    'Okra',
    'Okra',
    Icons.eco,
    'Low to medium',
    'First harvest about 50-60 days',
    'Full sun',
    [
      'Soak the seeds in water overnight.',
      'Sow the seeds about 2-3 cm deep.',
      'Thin the seedlings so the plants are not crowded.',
      'Water at the base of the plants and mulch around them.',
      'Harvest the pods while they are young and tender, and pick often.',
    ],
    [
      'It likes hot weather.',
      'Frequent picking helps the plant produce more pods.',
    ],
  ),
  Crop(
    'Eggplant',
    'Talong',
    Icons.local_florist,
    'Medium',
    'About 2-3 months after transplanting',
    'Full sun',
    [
      'Sow the seeds in a tray or small pots and keep them lightly moist.',
      'Transplant the seedlings when they are about 15 cm tall, in the late afternoon.',
      'Water at the base every day for the first week.',
      'Mulch around the plants.',
      'Harvest the fruits while the skin is still glossy.',
    ],
    [
      'Give seedlings some shade from the afternoon sun at first.',
      'Water the soil, not the leaves.',
    ],
  ),
  Crop(
    'Squash',
    'Kalabasa',
    Icons.yard,
    'Low to medium',
    'About 3-4 months',
    'Full sun',
    [
      'Make low mounds of loose soil mixed with compost.',
      'Plant 2-3 seeds per mound, about 2-3 cm deep.',
      'Keep the strongest seedling and remove the others.',
      'Let the vines spread over mulched ground or a trellis.',
      'Harvest when the rind is hard and the stem near the fruit is dry.',
    ],
    [
      'Water deeply but not too often.',
      'Mulch to keep the roots cool and moist.',
    ],
  ),
];

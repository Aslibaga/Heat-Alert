import 'package:flutter/material.dart';

class InfoSection {
  final String title;
  final IconData icon;
  final Color color;
  final String intro;
  final List<String> points;

  const InfoSection(this.title, this.icon, this.color, this.intro, this.points);
}

class Claim {
  final String statement;
  final bool isFact;
  final String explanation;

  const Claim(this.statement, this.isFact, this.explanation);
}

// A point written as "Label: text" will show the label in bold.
const List<InfoSection> elNinoSections = [
  InfoSection(
    'What is El Niño?',
    Icons.public,
    Colors.indigo,
    'El Niño is a natural climate pattern in which the surface water of the central and eastern tropical Pacific Ocean becomes warmer than usual. It is the warm phase of ENSO (El Niño-Southern Oscillation), and its effects reach many parts of the world.',
    [
      'The name: "El Niño" is Spanish for "the boy" and refers to the Christ child. Peruvian fishermen noticed unusually warm waters around Christmas time.',
      'ENSO has three states: El Niño (warmer Pacific), La Niña (cooler Pacific), and neutral (near normal). The "Southern Oscillation" part is the matching shift in air pressure and winds across the Pacific.',
      'How it is measured: Scientists track sea surface temperature in the Niño 3.4 region of the equatorial Pacific. A rise of about 0.5°C above average, together with a matching response in the atmosphere, is the usual sign of El Niño conditions.',
      'Not a storm: El Niño is not a typhoon or a single weather event. It is a long-lasting pattern that changes the odds of rain, heat, and drought over months.',
    ],
  ),
  InfoSection(
    'How does it happen?',
    Icons.waves,
    Colors.blue,
    'In normal years, strong trade winds blow from east to west across the tropical Pacific. They push warm surface water toward Asia and Australia, while cold, nutrient-rich water rises along the coast of South America.',
    [
      'During El Niño: The trade winds weaken or even reverse, so warm water spreads eastward toward South America.',
      'Rain follows the warm water: Heavy rainfall and thunderstorms shift away from the western Pacific (Philippines, Indonesia, northern Australia) toward the central and eastern Pacific.',
      'The result: Areas in the west often get less rain and more heat, while other parts of the world get more rain and flooding.',
      'Worldwide ripple effect: The shifted storms change the jet streams and wind patterns, which is how El Niño affects weather far from the Pacific (scientists call this teleconnection).',
    ],
  ),
  InfoSection('How often and how long?', Icons.schedule, Colors.teal, '', [
    'How often: El Niño returns every 2 to 7 years on average, with no fixed schedule.',
    'How long: A typical episode lasts about 9 to 12 months, though some last longer.',
    'How strong: Episodes are rated weak, moderate, strong, or very strong depending on how much warmer the water gets. Stronger events usually (but not always) cause bigger impacts.',
    'Usual timing: It often develops in the middle of the year, peaks in the last months of the year, and weakens in the following months.',
    'What comes after: It is often followed by neutral conditions or by La Niña, the cooler phase.',
  ]),
  InfoSection(
    'Effects around the world',
    Icons.language,
    Colors.deepPurple,
    'El Niño shifts weather far beyond the Pacific. Effects differ by region and by how strong the episode is, and no two El Niño events are exactly alike. These are the common tendencies.',
    [
      'Southeast Asia and Australia: Often drier than normal, with a higher risk of drought, wildfires, and smoke haze (for example in Indonesia and parts of Australia).',
      'South Asia: The monsoon tends to be weaker in many El Niño years, which raises the risk of drought for farms in India.',
      'Southern Africa: Often hotter and drier, which can cause crop failures and food shortages.',
      'East Africa: The short rains (October to December) are often heavier, with a risk of floods.',
      'Peru and Ecuador: Heavy rain and flooding along the coast. The warm water also disrupts fishing, such as anchovy catches.',
      'The Americas: The southern United States tends to be wetter in winter, parts of southern South America can be wetter, and parts of northern Brazil and the Amazon can turn drier.',
      'Oceans: Warm water can cause coral bleaching and change where fish are found.',
      'Global temperature: Global average temperature tends to rise during and shortly after a strong El Niño, and many record-hot years have been El Niño years.',
      'Food and economy: Poor harvests in major farming regions can push up prices of staples such as rice, sugar, wheat, and palm oil.',
      'Health: Heat illness, water shortages, and changes in diseases such as dengue and cholera can be linked to El Niño years.',
    ],
  ),
  InfoSection(
    'Effects in the Philippines',
    Icons.location_on,
    Colors.red,
    'In the Philippines, El Niño increases the chance of below-normal rainfall. Effects are often felt from the later months of the year through the following dry season. Impacts differ by region and by month, and some areas can still get heavy rain at times.',
    [
      'Rainfall: Below-normal rain can bring dry conditions, dry spells, and drought in many provinces.',
      'Heat: More dry and warm days, higher heat index values, and more people at risk of heat exhaustion and heatstroke.',
      'Water supply: Lower water levels in dams, rivers, and wells can lead to rationing and water interruptions. Households that depend on rain or shallow wells feel it first.',
      'Agriculture: Crops such as rice and corn can suffer from too little water, which reduces harvests and farmers income. Livestock also suffer from heat and lack of water.',
      'Power: Hydropower output can drop while demand for fans and air conditioning rises, which can strain the power supply.',
      'Fires: Dry grass and forests burn more easily, so grass fires and forest fires become more likely.',
      'Health: Heat-related illness, plus diseases linked to unsafe water and poor sanitation when water is scarce.',
      'Fisheries and coral: Warmer seas can bleach corals and change fish catch.',
      'Prices and livelihood: Lower harvests and fish catch can raise food prices and hurt incomes.',
      'Typhoons: El Niño does not stop typhoons. Storms tend to form farther east and can travel longer over warm water, so some become stronger.',
      'Rain reversal: PAGASA has noted that early in an El Niño, the habagat (southwest monsoon) can temporarily bring above-normal rain to western parts of the country.',
    ],
  ),
  InfoSection(
    'How PAGASA tracks it',
    Icons.notifications_active,
    Colors.orange,
    'PAGASA monitors the Pacific Ocean and uses an ENSO Alert and Warning System to tell the public what to expect.',
    [
      'El Niño Watch: Conditions are favorable for El Niño to develop within the next six months, with a probability of 55 percent or more. It is an early warning that gives time to prepare, not a sign that El Niño has already arrived.',
      'El Niño Alert: El Niño is becoming more likely to develop in the coming months.',
      'El Niño Advisory: El Niño conditions are present and expected to continue.',
      'Final El Niño Advisory: El Niño has ended.',
      'La Niña: The same system is used for La Niña, the cooler phase.',
      'Check the latest: The current status can change, so always check PAGASA for the latest advisory.',
    ],
  ),
  InfoSection(
    'Dry condition, dry spell, drought',
    Icons.water_drop_outlined,
    Colors.deepOrange,
    'PAGASA classifies provinces using monthly rainfall compared with the average.',
    [
      'Dry condition: 2 consecutive months of below-normal rainfall (21 to 60 percent less than average).',
      'Dry spell: 3 consecutive months of below-normal rainfall (21 to 60 percent less), or 2 consecutive months of way-below-normal rainfall (more than 60 percent less).',
      'Drought: 3 consecutive months of way-below-normal rainfall (more than 60 percent less), or 5 consecutive months of below-normal rainfall (21 to 60 percent less).',
      'Why it matters: Because these are measured over months, a few rainy days do not end a drought. Dams and groundwater take time to recover.',
      'Important: These are PAGASA definitions based on monthly rainfall and may be updated. The Dry Spell Tracker in this app is only a simple estimate of dry days in a row, not an official classification.',
    ],
  ),
  InfoSection(
    'Past El Niño events',
    Icons.history,
    Colors.brown,
    'El Niño has affected the Philippines many times.',
    [
      '1997-98: One of the strongest El Niño events on record, with widespread dry conditions.',
      '2009-10: A El Niño that brought dry conditions to parts of the country.',
      '2015-16: A strong event. PAGASA reported drought and dry spells in many provinces.',
      '2018-19: A weak El Niño that began in the last quarter of 2018 and ended in 2019, based on PAGASA updates.',
      '2023-24: PAGASA raised an El Niño Watch in March 2023, and dozens of provinces later experienced drought or dry spells.',
    ],
  ),
  InfoSection(
    'What you can do',
    Icons.checklist,
    Colors.green,
    'Preparing early makes a big difference. Use the other parts of this app:',
    [
      'Track conditions: Check Live Weather and the Dry Spell Tracker.',
      'Check your readiness: Take the Am I Prepared check and update your checklist.',
      'Save water: Open the Conserve Water and Filter Water guides.',
      'Protect food and income: See Food Storage and How to Plant.',
      'Know where to go: Save the emergency hotlines and check the Nearby Help Map.',
      'Stay informed: Follow PAGASA and your local government, and check News and Videos.',
    ],
  ),
];

const List<Claim> elNinoClaims = [
  Claim(
    'El Niño means no typhoon will hit the Philippines.',
    false,
    'El Niño does not stop typhoons. In some El Niño years fewer storms may cross the country, but those that form can travel longer over warm water and become stronger, and any storm can still bring heavy rain and flooding.',
  ),
  Claim(
    'During El Niño, it will not rain at all.',
    false,
    'Rainfall is more likely to be below normal, not zero. Rain, storms, and shear lines can still bring heavy rain and even floods, and some western areas can get above-normal habagat rain early on.',
  ),
  Claim(
    'El Niño only affects the Philippines.',
    false,
    'El Niño is a Pacific-wide pattern that changes weather around the world, from droughts in Indonesia, Australia, and southern Africa to floods in Peru and Ecuador.',
  ),
  Claim(
    'El Niño is just another name for summer.',
    false,
    'The dry season happens every year. El Niño is a separate ocean and atmosphere pattern that can make dry and hot conditions worse and longer than usual.',
  ),
  Claim(
    'El Niño happens every year.',
    false,
    'It is irregular, returning every 2 to 7 years on average, and an episode usually lasts about 9 to 12 months.',
  ),
  Claim(
    'El Niño is caused by the sun getting hotter.',
    false,
    'It comes from interaction between the ocean and the atmosphere in the tropical Pacific, mainly weaker trade winds and warmer surface water. It is not caused by a change in the sun.',
  ),
  Claim(
    'El Niño is a natural climate pattern that has happened for a very long time.',
    true,
    'El Niño is a natural part of the climate system, and records show it has occurred for centuries.',
  ),
  Claim(
    'Global warming and El Niño together can make temperatures even higher.',
    true,
    'Global warming did not create El Niño, but it raises the background temperature, so El Niño years can produce record-breaking heat.',
  ),
  Claim(
    'Scientists can forecast El Niño months ahead.',
    true,
    'By tracking ocean temperatures and using climate models, agencies like PAGASA can issue an El Niño Watch months early. Forecasts are not perfect, and the exact strength and local impacts are harder to predict.',
  ),
  Claim(
    'El Niño only hurts farmers.',
    false,
    'Farmers are hit hard, but El Niño also affects household water, electricity, health, fisheries, coral reefs, and food prices.',
  ),
  Claim(
    'La Niña is the opposite of El Niño and often brings more rain to the Philippines.',
    true,
    'La Niña is the cooler phase of ENSO. It often brings more rain to the Philippines, which can mean more floods, so preparedness still matters.',
  ),
  Claim(
    'If it rains once during El Niño, the drought is over.',
    false,
    'Drought is measured over months. A few rainy days do not refill dams and groundwater, and dry spells can continue even after a storm brings heavy rain.',
  ),
  Claim(
    'El Niño can bring too little rain in some places and too much in others.',
    true,
    'The shift in storms changes rainfall around the world, causing droughts in some regions and floods in others.',
  ),
];

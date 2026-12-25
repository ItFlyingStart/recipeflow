import 'library.dart';
import 'recipe.dart';
import 'recipe_types.dart';

// English and Dutch parts of ingredient names. The first section with a match
// wins, so exceptions such as "coconut milk" come before "milk".
const _words = [
  (
    Aisle.pantry,
    'coconut kokos stock broth bouillon tomatenblokjes tomatenpuree passata '
        'pindakaas peanut chickpea kikkererwt lentil linzen vinegar azijn '
        'mustard mosterd ketchup',
  ),
  (
    Aisle.spices,
    'dried gedroogde ground gemalen powder poeder cinnamon kaneel paprikapoeder '
        'oregano cumin komijn turmeric kurkuma nutmeg nootmuskaat salt zout '
        'peppercorn peperkorrel laurier thyme tijm rosemary rozemarijn',
  ),
  (Aisle.frozen, 'frozen diepvries ijs icecream'),
  (
    Aisle.produce,
    'tomato tomaat tomaten onion ui uien garlic knoflook carrot wortel leek '
        'prei potato aardappel pepper paprika courgette zucchini aubergine '
        'lettuce sla spinach spinazie cabbage kool broccoli bloemkool '
        'cauliflower celeriac selderij celery mushroom champignon apple appel '
        'pear peer banana banaan lemon citroen lime limoen orange sinaasappel '
        'berry bes aardbei basil basilicum parsley peterselie coriander '
        'koriander ginger gember cucumber komkommer avocado bean boon bonen',
  ),
  (
    Aisle.meatAndFish,
    'chicken kip kippen kipfilet beef rund pork varken lamb lams mince gehakt bacon spek ham '
        'sausage worst fish vis salmon zalm tuna tonijn cod kabeljauw shrimp '
        'prawn garnaal garnalen',
  ),
  (
    Aisle.dairyAndEggs,
    'milk melk butter boter cream room cheese kaas yoghurt yogurt egg ei '
        'eieren kwark mozzarella parmesan parmezaan',
  ),
  (Aisle.bakery, 'bread brood baguette bun broodje tortilla pita'),
  (
    Aisle.pantry,
    'pasta spaghetti rice rijst flour bloem meel sugar suiker oil olie oats '
        'havermout noodle noedel honey honing syrup stroop yeast gist nut noot '
        'noten chocolate chocola',
  ),
  (Aisle.drinks, 'wine wijn beer bier juice sap water coffee koffie tea thee'),
];

final _known = [
  for (final (aisle, words) in _words) (aisle, searchWords(words)),
];

/// Where to look for an ingredient whose section the user did not choose.
Aisle suggestAisle(LocalText name) {
  final words = searchWords('${name.en ?? ''} ${name.nl ?? ''}');
  for (final (aisle, known) in _known) {
    for (final word in words) {
      // Short words must match completely: "ei" is not in "eikenblad".
      if (known.any((k) => k.length <= 4 ? k == word : word.contains(k))) {
        return aisle;
      }
    }
  }
  return Aisle.other;
}

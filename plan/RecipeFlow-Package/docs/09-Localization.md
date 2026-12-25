# Localization
Use Flutter gen_l10n with app_en.arb and app_nl.arb. Keep UI strings out of widgets. Recipe content has optional English and Dutch fields; display selected locale, then original language. Preserve user text; translation is not automatic.

| English | Dutch |
|---|---|
| Home | Home |
| My recipes | Mijn recepten |
| Add recipe | Recept toevoegen |
| Start cooking | Begin met koken |
| Ingredients | Ingrediënten |
| Preparation | Voorbereiding |
| Next step | Volgende stap |
| Previous step | Vorige stap |
| Shopping list | Boodschappenlijst |
| Favourites | Favorieten |
| Cooking mode | Kookmodus |
| Resume | Hervatten |
| Finished | Klaar |
| Save | Opslaan |
| Timer | Timer |

Use locale-aware pluralization, dates, decimals and units. Do not translate stored quantities or overwrite original text.

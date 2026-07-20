// ─────────────────────────────────────────────
// FLAG FACTS DATABASE
// Contains capital city + fun flag fact
// for every country used in the quiz.
// Used by: answer_button.dart (wrong answer card)
//          results_screen.dart (did you know card)
// ─────────────────────────────────────────────

class FlagFact {
  const FlagFact({
    required this.capital,
    required this.funFact,
  });

  final String capital;
  final String funFact;
}

class FlagFacts {
  FlagFacts._();

  /// Get fact for a country code
  /// Returns null if not in database
  static FlagFact? get(String code) => _facts[code.toLowerCase()];

  /// Get a random fact for results screen
  static FlagFact? random(List<String> codesFromRound) {
    for (final code in codesFromRound.reversed) {
      final fact = get(code);
      if (fact != null) return fact;
    }
    return null;
  }

  static const Map<String, FlagFact> _facts = {

    // ── Africa ───────────────────────────────────

    'dz': FlagFact(capital: 'Algiers',       funFact: 'The crescent and star on Algeria\'s flag are symbols of Islam, the state religion.'),
    'ao': FlagFact(capital: 'Luanda',        funFact: 'Angola\'s flag features a machete and cogwheel, symbols of workers and industry.'),
    'bj': FlagFact(capital: 'Porto-Novo',    funFact: 'Benin\'s simple green, yellow and red stripes represent hope, wealth and courage.'),
    'bw': FlagFact(capital: 'Gaborone',      funFact: 'Botswana\'s blue and white stripes with a black band represent water, peace and the zebra.'),
    'bf': FlagFact(capital: 'Ouagadougou',   funFact: 'Burkina Faso means "Land of Upright People" — its flag has a gold star for guidance.'),
    'bi': FlagFact(capital: 'Gitega',        funFact: 'Burundi\'s flag has three red stars representing the three ethnic groups: Hutu, Tutsi and Twa.'),
    'cm': FlagFact(capital: 'Yaoundé',       funFact: 'Cameroon\'s flag is nearly identical to Senegal\'s — only a small gold star sets them apart.'),
    'cv': FlagFact(capital: 'Praia',         funFact: 'Cape Verde\'s ten stars represent the ten main islands that make up the archipelago.'),
    'cf': FlagFact(capital: 'Bangui',        funFact: 'The single red vertical stripe on Central African Republic\'s flag symbolizes blood shed for independence.'),
    'td': FlagFact(capital: 'N\'Djamena',    funFact: 'Chad\'s flag is almost identical to Romania\'s — the only difference is a tiny shade of blue.'),
    'km': FlagFact(capital: 'Moroni',        funFact: 'Comoros has four stars and four stripes representing its four main islands.'),
    'cg': FlagFact(capital: 'Brazzaville',   funFact: 'Republic of Congo uses a diagonal stripe design unique among African nations.'),
    'cd': FlagFact(capital: 'Kinshasa',      funFact: 'DR Congo\'s flag has a diagonal red stripe — a symbol of the blood of martyrs.'),
    'dj': FlagFact(capital: 'Djibouti',      funFact: 'Djibouti\'s red triangle represents the Afar people, one of two major ethnic groups.'),
    'eg': FlagFact(capital: 'Cairo',         funFact: 'Egypt\'s flag features the Eagle of Saladin, a symbol used since the Middle Ages.'),
    'gq': FlagFact(capital: 'Malabo',        funFact: 'Equatorial Guinea is the only Spanish-speaking country in sub-Saharan Africa.'),
    'er': FlagFact(capital: 'Asmara',        funFact: 'Eritrea\'s olive branch has 30 leaves — representing the 30 years of struggle for independence.'),
    'sz': FlagFact(capital: 'Mbabane',       funFact: 'Eswatini\'s flag features a traditional Nguni shield and two spears.'),
    'et': FlagFact(capital: 'Addis Ababa',   funFact: 'Ethiopia is the only African country never colonized, and its flag inspired many other African nations.'),
    'ga': FlagFact(capital: 'Libreville',    funFact: 'Gabon\'s green, yellow and blue represent forests, the equator and the sea.'),
    'gm': FlagFact(capital: 'Banjul',        funFact: 'Gambia\'s thin blue stripe represents the Gambia River flowing through the country.'),
    'gh': FlagFact(capital: 'Accra',         funFact: 'Ghana was the first sub-Saharan African country to gain independence. Its black star inspired many African flags.'),
    'gn': FlagFact(capital: 'Conakry',       funFact: 'Guinea\'s flag uses the same Pan-African colors as many neighboring nations.'),
    'gw': FlagFact(capital: 'Bissau',        funFact: 'Guinea-Bissau\'s black star symbolizes African unity in the struggle for independence.'),
    'ci': FlagFact(capital: 'Yamoussoukro',  funFact: 'Côte d\'Ivoire\'s flag looks like Ireland\'s flag but reversed — orange, white and green.'),
    'ke': FlagFact(capital: 'Nairobi',       funFact: 'Kenya\'s Maasai shield and spears on its flag represent defense of freedom.'),
    'ls': FlagFact(capital: 'Maseru',        funFact: 'Lesotho\'s flag features a Basotho hat called a mokorotlo — unique among world flags.'),
    'lr': FlagFact(capital: 'Monrovia',      funFact: 'Liberia\'s flag closely resembles the USA\'s — it was founded by freed American slaves.'),
    'ly': FlagFact(capital: 'Tripoli',       funFact: 'Libya\'s flag is one of the world\'s simplest — just a black field with a white crescent and star.'),
    'mg': FlagFact(capital: 'Antananarivo',  funFact: 'Madagascar\'s white and red come from the Merina Kingdom, while green represents the coastal peoples.'),
    'mw': FlagFact(capital: 'Lilongwe',      funFact: 'Malawi\'s rising sun represents the dawn of hope and freedom for Africa.'),
    'ml': FlagFact(capital: 'Bamako',        funFact: 'Mali\'s flag uses the same green, yellow and red Pan-African colors as many West African nations.'),
    'mr': FlagFact(capital: 'Nouakchott',    funFact: 'Mauritania updated its flag in 2017, adding two red stripes to honor martyrs of the nation.'),
    'mu': FlagFact(capital: 'Port Louis',    funFact: 'Mauritius has four horizontal stripes — each color represents a different aspect of the nation\'s identity.'),
    'ma': FlagFact(capital: 'Rabat',         funFact: 'Morocco\'s green pentagram is the Seal of Solomon, one of the oldest symbols in the Middle East.'),
    'mz': FlagFact(capital: 'Maputo',        funFact: 'Mozambique is the only country with a modern firearm (AK-47) on its national flag.'),
    'na': FlagFact(capital: 'Windhoek',      funFact: 'Namibia\'s blue diagonal represents the Atlantic Ocean and the country\'s precious water resources.'),
    'ne': FlagFact(capital: 'Niamey',        funFact: 'Niger\'s orange circle represents the sun, a vital force in this Saharan nation.'),
    'ng': FlagFact(capital: 'Abuja',         funFact: 'Nigeria\'s simple green-white-green design represents agriculture and peace — no symbols needed.'),
    'rw': FlagFact(capital: 'Kigali',        funFact: 'Rwanda redesigned its flag in 2001 after the genocide, replacing red with lighter colors for healing.'),
    'st': FlagFact(capital: 'São Tomé',      funFact: 'São Tomé and Príncipe\'s two black stars represent its two main islands.'),
    'sn': FlagFact(capital: 'Dakar',         funFact: 'Senegal\'s green star represents hope and Islam, the majority religion.'),
    'sc': FlagFact(capital: 'Victoria',      funFact: 'Seychelles has a unique sunburst design with five colored rays spreading from the bottom left corner.'),
    'sl': FlagFact(capital: 'Freetown',      funFact: 'Sierra Leone\'s green represents agriculture, white represents peace and blue represents the Atlantic Ocean.'),
    'so': FlagFact(capital: 'Mogadishu',     funFact: 'Somalia\'s five-pointed star represents the five territories where Somalis historically lived.'),
    'za': FlagFact(capital: 'Pretoria',      funFact: 'South Africa\'s flag has 6 colors — more than any other national flag. The Y-shape symbolizes unity.'),
    'ss': FlagFact(capital: 'Juba',          funFact: 'South Sudan became the world\'s newest country in 2011. Its blue stripe represents the Nile River.'),
    'sd': FlagFact(capital: 'Khartoum',      funFact: 'Sudan\'s green triangle represents Islam and prosperity in this predominantly Muslim country.'),
    'tz': FlagFact(capital: 'Dodoma',        funFact: 'Tanzania\'s diagonal stripe design merges the flags of Tanganyika and Zanzibar after their union.'),
    'tg': FlagFact(capital: 'Lomé',          funFact: 'Togo\'s red square with white star in the top left corner represents courage and loyalty.'),
    'tn': FlagFact(capital: 'Tunis',         funFact: 'Tunisia\'s crescent and star design dates back to the Ottoman Empire era.'),
    'ug': FlagFact(capital: 'Kampala',       funFact: 'Uganda\'s flag features the Grey Crowned Crane — the national bird and a symbol of gentleness.'),
    'zm': FlagFact(capital: 'Lusaka',        funFact: 'Zambia\'s eagle in flight represents freedom and the nation\'s ability to rise above its challenges.'),
    'zw': FlagFact(capital: 'Harare',        funFact: 'Zimbabwe\'s Zimbabwe Bird is a soapstone sculpture found at the ancient ruins of Great Zimbabwe.'),

    // ── Asia ─────────────────────────────────────

    'af': FlagFact(capital: 'Kabul',         funFact: 'Afghanistan has changed its flag more than any other country — over 20 times in the last century.'),
    'am': FlagFact(capital: 'Yerevan',       funFact: 'Armenia\'s red represents blood shed for survival, blue represents the sky and orange represents courage.'),
    'az': FlagFact(capital: 'Baku',          funFact: 'Azerbaijan\'s crescent and star represent the country as a Muslim-majority nation.'),
    'bh': FlagFact(capital: 'Manama',        funFact: 'Bahrain\'s serrated white edge has 5 points representing the five pillars of Islam.'),
    'bd': FlagFact(capital: 'Dhaka',         funFact: 'Bangladesh\'s red circle is offset to the left so it appears centered when the flag is flying.'),
    'bt': FlagFact(capital: 'Thimphu',       funFact: 'Bhutan means "Land of the Thunder Dragon" — and its flag proudly displays a white dragon.'),
    'bn': FlagFact(capital: 'Bandar Seri Begawan', funFact: 'Brunei\'s crest features a parasol, a symbol of royalty in Southeast Asian tradition.'),
    'kh': FlagFact(capital: 'Phnom Penh',    funFact: 'Cambodia is one of only three countries with a building on its flag — the ancient Angkor Wat temple.'),
    'cn': FlagFact(capital: 'Beijing',       funFact: 'China\'s four small stars represent the four social classes, surrounding the large star of the Communist Party.'),
    'cy': FlagFact(capital: 'Nicosia',       funFact: 'Cyprus is the only country whose flag shows a map of the country itself.'),
    'ge': FlagFact(capital: 'Tbilisi',       funFact: 'Georgia\'s flag with five crosses dates back to the 5th century, making it one of the world\'s oldest flag designs.'),
    'in': FlagFact(capital: 'New Delhi',     funFact: 'India\'s Ashoka Chakra (wheel) has 24 spokes representing 24 hours in a day and the cycle of life.'),
    'id': FlagFact(capital: 'Jakarta',       funFact: 'Indonesia\'s flag is almost identical to Monaco\'s — just slightly different in proportions.'),
    'ir': FlagFact(capital: 'Tehran',        funFact: 'Iran\'s flag has "Allahu Akbar" written 22 times on the borders — once for each day of the revolution.'),
    'iq': FlagFact(capital: 'Baghdad',       funFact: 'Iraq\'s flag has changed multiple times. The current version bears "Allahu Akbar" in Kufic script.'),
    'il': FlagFact(capital: 'Jerusalem',     funFact: 'Israel\'s blue and white stripes are based on the traditional Jewish prayer shawl (tallit).'),
    'jp': FlagFact(capital: 'Tokyo',         funFact: 'Japan\'s flag is called "Hinomaru" meaning "Circle of the Sun". Japan is nicknamed the Land of the Rising Sun.'),
    'jo': FlagFact(capital: 'Amman',         funFact: 'Jordan\'s white star has seven points representing the seven verses of the Quran\'s opening chapter.'),
    'kz': FlagFact(capital: 'Astana',        funFact: 'Kazakhstan\'s sky blue represents the infinite sky, while the golden sun has 32 rays.'),
    'kw': FlagFact(capital: 'Kuwait City',   funFact: 'Kuwait\'s black trapezoid represents oil fields that made the country wealthy.'),
    'kg': FlagFact(capital: 'Bishkek',       funFact: 'Kyrgyzstan\'s flag shows the top of a yurt (traditional tent) viewed from inside looking up.'),
    'la': FlagFact(capital: 'Vientiane',     funFact: 'Laos is the only communist country in Southeast Asia whose flag does not feature red and gold only.'),
    'lb': FlagFact(capital: 'Beirut',        funFact: 'Lebanon\'s famous Cedar tree has appeared on the nation\'s flag since 1943.'),
    'my': FlagFact(capital: 'Kuala Lumpur',  funFact: 'Malaysia\'s 14 stripes and 14-point star represent its 13 states plus the federal government.'),
    'mv': FlagFact(capital: 'Malé',          funFact: 'Maldives\' crescent moon points upward representing progress — unique among Islamic countries\' flags.'),
    'mn': FlagFact(capital: 'Ulaanbaatar',   funFact: 'Mongolia\'s soyombo symbol is a complex geometric figure representing freedom and independence.'),
    'mm': FlagFact(capital: 'Naypyidaw',     funFact: 'Myanmar\'s flag has a large white star representing the union of its many ethnic groups.'),
    'np': FlagFact(capital: 'Kathmandu',     funFact: 'Nepal has the world\'s only non-rectangular national flag — it\'s a double pennant shape.'),
    'kp': FlagFact(capital: 'Pyongyang',     funFact: 'North Korea\'s red star represents communism, while the blue stripes represent sovereignty.'),
    'om': FlagFact(capital: 'Muscat',        funFact: 'Oman\'s national emblem (khanjar dagger) is one of the most recognizable symbols in the Gulf region.'),
    'pk': FlagFact(capital: 'Islamabad',     funFact: 'Pakistan\'s white stripe represents the non-Muslim minorities living in the country.'),
    'ps': FlagFact(capital: 'Ramallah',      funFact: 'Palestine\'s flag uses the Pan-Arab colors shared by many Arab nations.'),
    'ph': FlagFact(capital: 'Manila',        funFact: 'Philippines\' flag is flown upside down during wartime — red stripe up instead of blue.'),
    'qa': FlagFact(capital: 'Doha',         funFact: 'Qatar\'s flag is the only national flag with a width more than twice its height in official proportions.'),
    'sa': FlagFact(capital: 'Riyadh',        funFact: 'Saudi Arabia\'s flag cannot be flown at half-mast because it bears the Shahada (Islamic declaration of faith).'),
    'sg': FlagFact(capital: 'Singapore',     funFact: 'Singapore\'s five stars represent democracy, peace, progress, justice and equality.'),
    'kr': FlagFact(capital: 'Seoul',         funFact: 'South Korea\'s Taegukgi has the yin-yang symbol representing balance and the four trigrams from the I Ching.'),
    'lk': FlagFact(capital: 'Sri Jayawardenepura Kotte', funFact: 'Sri Lanka\'s lion flag is one of the oldest national flags in the world, used since the 5th century.'),
    'sy': FlagFact(capital: 'Damascus',      funFact: 'Syria\'s two green stars represent Egypt and Syria — relics of their brief political union.'),
    'tw': FlagFact(capital: 'Taipei',        funFact: 'Taiwan\'s Blue Sky White Sun design was created in 1895 and predates the People\'s Republic of China\'s flag.'),
    'tj': FlagFact(capital: 'Dushanbe',      funFact: 'Tajikistan\'s crown with seven stars represents the unity of all social groups under the nation\'s sovereignty.'),
    'th': FlagFact(capital: 'Bangkok',       funFact: 'Thailand\'s flag was redesigned in 1917 when King Rama VI reversed the middle stripe to show solidarity with WWI Allies.'),
    'tl': FlagFact(capital: 'Dili',          funFact: 'Timor-Leste\'s black triangle represents colonialism to be overcome, and the star guides toward the future.'),
    'tr': FlagFact(capital: 'Ankara',        funFact: 'Turkey\'s crescent and star design is said to reflect a pool of blood with a crescent moon after a battle.'),
    'tm': FlagFact(capital: 'Ashgabat',      funFact: 'Turkmenistan\'s flag has the world\'s most complex flag design — featuring intricate carpet patterns.'),
    'ae': FlagFact(capital: 'Abu Dhabi',     funFact: 'UAE\'s red vertical stripe was inspired by the flag of the Kharijite dynasty that once ruled the region.'),
    'uz': FlagFact(capital: 'Tashkent',      funFact: 'Uzbekistan\'s flag has 12 stars representing the months of the year and the signs of the zodiac.'),
    'vn': FlagFact(capital: 'Hanoi',         funFact: 'Vietnam\'s five-pointed gold star represents the five main classes: workers, peasants, soldiers, intellectuals and youth.'),
    'ye': FlagFact(capital: 'Sana\'a',       funFact: 'Yemen\'s red, white and black stripes are the Pan-Arab colors shared across the Middle East.'),

    // ── Europe ───────────────────────────────────

    'al': FlagFact(capital: 'Tirana',        funFact: 'Albania\'s double-headed eagle dates back to the 15th century hero Gjergj Kastrioti Skanderbeg.'),
    'ad': FlagFact(capital: 'Andorra la Vella', funFact: 'Andorra\'s coat of arms includes a bishop and a count — representing its unique co-principality status.'),
    'at': FlagFact(capital: 'Vienna',        funFact: 'Austria\'s flag is one of the oldest in the world — Duke Leopold V designed it after battle in 1191.'),
    'by': FlagFact(capital: 'Minsk',         funFact: 'Belarus\' decorative red and white pattern on the left represents traditional embroidery.'),
    'be': FlagFact(capital: 'Brussels',      funFact: 'Belgium\'s vertical black, yellow and red stripes are based on the old Duchy of Brabant\'s colors.'),
    'ba': FlagFact(capital: 'Sarajevo',      funFact: 'Bosnia\'s flag stars represent Europe — infinite stars extending beyond the flag\'s edges.'),
    'bg': FlagFact(capital: 'Sofia',         funFact: 'Bulgaria\'s white, green and red stripes match Russia\'s but in different order — both influenced by Pan-Slavic colors.'),
    'hr': FlagFact(capital: 'Zagreb',        funFact: 'Croatia\'s checkerboard coat of arms (šahovnica) has been the symbol of Croatian kings since medieval times.'),
    'cz': FlagFact(capital: 'Prague',        funFact: 'Czechoslovakia split in 1993, but the Czech Republic kept the original flag design — Slovakia got a new one.'),
    'dk': FlagFact(capital: 'Copenhagen',    funFact: 'Denmark\'s Dannebrog is the world\'s oldest national flag still in use — legend says it fell from the sky in 1219.'),
    'ee': FlagFact(capital: 'Tallinn',       funFact: 'Estonia\'s blue represents the sky and loyalty, black represents the dark past and white represents hope.'),
    'fi': FlagFact(capital: 'Helsinki',      funFact: 'Finland\'s blue cross represents the thousands of blue lakes across the country.'),
    'fr': FlagFact(capital: 'Paris',         funFact: 'France\'s tricolor was adopted during the Revolution — blue and red for Paris, white for the royal family.'),
    'de': FlagFact(capital: 'Berlin',        funFact: 'Germany\'s black, red and gold dates back to the Frankfurt Parliament of 1848, a symbol of German unity.'),
    'gr': FlagFact(capital: 'Athens',        funFact: 'Greece\'s nine stripes represent the nine syllables of "Eleftheria i Thanatos" — Freedom or Death.'),
    'hu': FlagFact(capital: 'Budapest',      funFact: 'Hungary\'s red, white and green were first used together during the 1848 revolution against Austria.'),
    'is': FlagFact(capital: 'Reykjavik',     funFact: 'Iceland\'s flag represents fire (red), ice (white) and the ocean surrounding the volcanic island (blue).'),
    'ie': FlagFact(capital: 'Dublin',        funFact: 'Ireland\'s orange represents Protestant Irish, green represents Catholic Irish, and white represents peace between them.'),
    'it': FlagFact(capital: 'Rome',          funFact: 'Italy\'s tricolor was inspired by France\'s flag during Napoleon\'s Italian campaigns in 1796.'),
    'xk': FlagFact(capital: 'Pristina',      funFact: 'Kosovo declared independence in 2008 — one of the world\'s newest countries, with a map of itself on its flag.'),
    'lv': FlagFact(capital: 'Riga',          funFact: 'Latvia\'s dark red is called "Latvian red" — according to legend, a wounded warrior was wrapped in a white sheet.'),
    'li': FlagFact(capital: 'Vaduz',         funFact: 'Liechtenstein added a gold crown to its flag after discovering it was identical to Haiti\'s at the 1936 Olympics.'),
    'lt': FlagFact(capital: 'Vilnius',       funFact: 'Lithuania\'s yellow represents grain fields, green the forests and red the blood of heroes.'),
    'lu': FlagFact(capital: 'Luxembourg City', funFact: 'Luxembourg\'s flag is nearly identical to the Netherlands\' but uses a lighter shade of blue.'),
    'mt': FlagFact(capital: 'Valletta',      funFact: 'Malta\'s George Cross was awarded by King George VI for the island\'s heroic resistance in WWII.'),
    'md': FlagFact(capital: 'Chișinău',      funFact: 'Moldova\'s coat of arms features an eagle with an olive branch — identical in design to Romania\'s.'),
    'mc': FlagFact(capital: 'Monaco',        funFact: 'Monaco\'s red and white flag is identical to Indonesia\'s — both are among the world\'s oldest flag designs.'),
    'me': FlagFact(capital: 'Podgorica',     funFact: 'Montenegro\'s golden eagle is a symbol of sovereignty and dates back to medieval Montenegrin rulers.'),
    'nl': FlagFact(capital: 'Amsterdam',     funFact: 'The Netherlands\' flag influenced many other flags worldwide, including Russia\'s and France\'s tricolor.'),
    'mk': FlagFact(capital: 'Skopje',        funFact: 'North Macedonia\'s sun was changed after a dispute with Greece over the original Vergina Sun design.'),
    'no': FlagFact(capital: 'Oslo',          funFact: 'Norway\'s flag contains the flags of France, Netherlands, Denmark, Finland and Sweden hidden within its cross design.'),
    'pl': FlagFact(capital: 'Warsaw',        funFact: 'Poland\'s white and red are the colors of the White Eagle — the national emblem since the 13th century.'),
    'pt': FlagFact(capital: 'Lisbon',        funFact: 'Portugal\'s armillary sphere represents the Age of Discovery when Portugal mapped the world\'s oceans.'),
    'ro': FlagFact(capital: 'Bucharest',     funFact: 'Romania\'s blue, yellow and red tricolor was inspired by the French Revolution of 1848.'),
    'ru': FlagFact(capital: 'Moscow',        funFact: 'Russia\'s tricolor was introduced by Peter the Great, inspired by the Dutch flag during his visit to the Netherlands.'),
    'sm': FlagFact(capital: 'San Marino',    funFact: 'San Marino claims to be the world\'s oldest republic, founded in 301 AD. Its flag has towers representing three fortresses.'),
    'rs': FlagFact(capital: 'Belgrade',      funFact: 'Serbia\'s double-headed eagle is one of the oldest heraldic symbols in Europe, used since medieval times.'),
    'sk': FlagFact(capital: 'Bratislava',    funFact: 'Slovakia\'s double cross on its coat of arms represents Christianity and the three Carpathian mountain ranges.'),
    'si': FlagFact(capital: 'Ljubljana',     funFact: 'Slovenia\'s three peaks represent Mount Triglav — the highest peak in the Julian Alps.'),
    'es': FlagFact(capital: 'Madrid',        funFact: 'Spain\'s coat of arms features the Pillars of Hercules — the ancient gateway to the Atlantic at Gibraltar.'),
    'se': FlagFact(capital: 'Stockholm',     funFact: 'Sweden\'s yellow cross on blue represents Christianity. The colors come from the Swedish coat of arms.'),
    'ch': FlagFact(capital: 'Bern',          funFact: 'Switzerland is one of only two square national flags in the world — the other is Vatican City.'),
    'ua': FlagFact(capital: 'Kyiv',          funFact: 'Ukraine\'s blue and yellow represent the sky above golden wheat fields — a symbol of the fertile land.'),
    'gb': FlagFact(capital: 'London',        funFact: 'The Union Jack combines three crosses: St. George (England), St. Andrew (Scotland) and St. Patrick (Ireland).'),
    'va': FlagFact(capital: 'Vatican City',  funFact: 'Vatican City is one of only two square national flags. The yellow and white represent the Pope\'s temporal and spiritual power.'),

    // ── Americas ─────────────────────────────────

    'ag': FlagFact(capital: 'Saint John\'s', funFact: 'Antigua and Barbuda\'s rising sun has seven points representing six parishes plus Barbuda.'),
    'ar': FlagFact(capital: 'Buenos Aires',  funFact: 'Argentina\'s "Sun of May" commemorates the May Revolution of 1810 that led to independence.'),
    'bs': FlagFact(capital: 'Nassau',        funFact: 'Bahamas\' black triangle represents the unity and determination of the Bahamian people.'),
    'bb': FlagFact(capital: 'Bridgetown',    funFact: 'Barbados\' broken trident symbolizes the break from its colonial past as a British territory.'),
    'bz': FlagFact(capital: 'Belmopan',      funFact: 'Belize has the only flag in the world with human figures on it — two woodcutters representing its history.'),
    'bo': FlagFact(capital: 'Sucre',         funFact: 'Bolivia is one of two landlocked countries in South America. Its red represents bravery, yellow resources and green nature.'),
    'br': FlagFact(capital: 'Brasília',      funFact: 'Brazil\'s flag shows the night sky over Rio de Janeiro on November 15, 1889 — the day the republic was proclaimed.'),
    'ca': FlagFact(capital: 'Ottawa',        funFact: 'Canada\'s maple leaf design was only adopted in 1965 — before that it had the British Union Jack.'),
    'cl': FlagFact(capital: 'Santiago',      funFact: 'Chile\'s white star is called "La Estrella Solitaria" — The Lone Star — a symbol of honor and progress.'),
    'co': FlagFact(capital: 'Bogotá',        funFact: 'Colombia\'s yellow, blue and red were chosen by Francisco de Miranda who used the same colors for Venezuela and Ecuador.'),
    'cr': FlagFact(capital: 'San José',      funFact: 'Costa Rica\'s wider red stripe was added in 1848, inspired by the French tricolor.'),
    'cu': FlagFact(capital: 'Havana',        funFact: 'Cuba\'s lone star represents independence. The triangle represents equality, fraternity and freedom.'),
    'dm': FlagFact(capital: 'Roseau',        funFact: 'Dominica\'s flag features the Sisserou parrot — a critically endangered bird found only in Dominica.'),
    'do': FlagFact(capital: 'Santo Domingo', funFact: 'Dominican Republic is the only country whose flag features a Bible — open to the Gospel of John.'),
    'ec': FlagFact(capital: 'Quito',         funFact: 'Ecuador\'s coat of arms features a condor — the largest flying bird in the world.'),
    'sv': FlagFact(capital: 'San Salvador',  funFact: 'El Salvador\'s five volcanoes on its coat of arms represent the five Central American countries.'),
    'gd': FlagFact(capital: 'Saint George\'s', funFact: 'Grenada\'s flag features a nutmeg — the spice that made the island famous as the "Island of Spice."'),
    'gt': FlagFact(capital: 'Guatemala City', funFact: 'Guatemala\'s quetzal bird is one of the most beautiful birds in the world and a symbol of freedom.'),
    'gy': FlagFact(capital: 'Georgetown',    funFact: 'Guyana\'s "Golden Arrowhead" design represents the arrow-like shape of the country and its mineral wealth.'),
    'ht': FlagFact(capital: 'Port-au-Prince', funFact: 'Haiti was the world\'s first Black republic and the first country to gain independence through a slave revolt in 1804.'),
    'hn': FlagFact(capital: 'Tegucigalpa',   funFact: 'Honduras\' five stars represent the five Central American countries of the former Federal Republic.'),
    'jm': FlagFact(capital: 'Kingston',      funFact: 'Jamaica is the only flag with neither red, white nor blue — using only black, gold and green.'),
    'mx': FlagFact(capital: 'Mexico City',   funFact: 'Mexico\'s eagle eating a serpent on a cactus comes from an Aztec legend about where to build their city.'),
    'ni': FlagFact(capital: 'Managua',       funFact: 'Nicaragua\'s rainbow triangle represents equality and liberty in this Central American nation.'),
    'pa': FlagFact(capital: 'Panama City',   funFact: 'Panama\'s four quarters represent the two main political parties at independence — Conservative and Liberal.'),
    'py': FlagFact(capital: 'Asunción',      funFact: 'Paraguay is one of very few countries with different emblems on each side of its flag.'),
    'pe': FlagFact(capital: 'Lima',          funFact: 'Peru\'s red and white were chosen because a flamingo appeared before General San Martín before battle.'),
    'kn': FlagFact(capital: 'Basseterre',    funFact: 'Saint Kitts and Nevis\' two stars represent hope and liberty for each of its two islands.'),
    'lc': FlagFact(capital: 'Castries',      funFact: 'Saint Lucia\'s twin peaks represent the Piton mountains — iconic volcanic plugs on the island.'),
    'vc': FlagFact(capital: 'Kingstown',     funFact: 'Saint Vincent\'s three diamonds in a "V" shape stand for Vincent — making it the only flag spelling a letter.'),
    'sr': FlagFact(capital: 'Paramaribo',    funFact: 'Suriname\'s green represents forests covering 90% of the country — one of the world\'s most forested nations.'),
    'tt': FlagFact(capital: 'Port of Spain', funFact: 'Trinidad and Tobago\'s diagonal black stripe represents earth and the dedication of the people.'),
    'us': FlagFact(capital: 'Washington D.C.', funFact: 'The USA\'s 50 stars represent 50 states and 13 stripes represent the original 13 colonies.'),
    'uy': FlagFact(capital: 'Montevideo',    funFact: 'Uruguay\'s Sun of May is identical to Argentina\'s — both gained independence together from Spain.'),
    've': FlagFact(capital: 'Caracas',       funFact: 'Venezuela\'s eight stars were added by Hugo Chávez in 2006 to represent the original eight provinces.'),

    // ── Oceania ───────────────────────────────────

    'au': FlagFact(capital: 'Canberra',      funFact: 'Australia\'s Commonwealth Star has seven points — six for states and one for territories.'),
    'fj': FlagFact(capital: 'Suva',          funFact: 'Fiji\'s Union Jack reflects its British colonial history. The shield shows sugarcane, a British lion and a dove.'),
    'ki': FlagFact(capital: 'South Tarawa',  funFact: 'Kiribati\'s flag shows a frigate bird over a rising sun — representing freedom over the Pacific Ocean.'),
    'mh': FlagFact(capital: 'Majuro',        funFact: 'Marshall Islands\' diagonal stripe goes from lower left to upper right, representing the equator.'),
    'fm': FlagFact(capital: 'Palikir',       funFact: 'Micronesia\'s four stars represent its four island groups: Chuuk, Pohnpei, Kosrae and Yap.'),
    'nr': FlagFact(capital: 'Yaren',         funFact: 'Nauru\'s star has 12 points representing its 12 indigenous tribes. The island sits just south of the equator.'),
    'nz': FlagFact(capital: 'Wellington',    funFact: 'New Zealand\'s Southern Cross constellation has only 4 stars — other countries show 5.'),
    'pw': FlagFact(capital: 'Ngerulmud',     funFact: 'Palau\'s golden circle represents the moon — more important in Palauan culture than the sun.'),
    'pg': FlagFact(capital: 'Port Moresby',  funFact: 'Papua New Guinea\'s bird of paradise is one of the most exotic birds in the world.'),
    'ws': FlagFact(capital: 'Apia',          funFact: 'Samoa\'s Southern Cross has five stars — representing Samoa\'s location in the South Pacific.'),
    'sb': FlagFact(capital: 'Honiara',       funFact: 'Solomon Islands\' five stars represent its five main island groups. The diagonal stripe represents the equator.'),
    'to': FlagFact(capital: 'Nuku\'alofa',   funFact: 'Tonga\'s red cross represents Christianity. It\'s the only Pacific island nation never formally colonized.'),
    'tv': FlagFact(capital: 'Funafuti',      funFact: 'Tuvalu\'s nine stars represent its nine inhabited islands. It\'s the fourth smallest country in the world.'),
    'vu': FlagFact(capital: 'Port Vila',     funFact: 'Vanuatu\'s boar tusk and fern represent prosperity and peace in local Melanesian culture.'),
  };
}
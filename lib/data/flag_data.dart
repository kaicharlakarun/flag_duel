import '../models/country_model.dart';
import '../core/constants.dart';

// ─────────────────────────────────────────────
// FLAG DATA
// All 254 countries and territories from Flagpedia
// ISO 3166-1 alpha-2 codes match webp filenames exactly
// e.g. 'us' → assets/flags/us.webp
// ─────────────────────────────────────────────

class FlagData {
  FlagData._();

  static final List<Country> all = [
    // ── Africa (54 countries + territories) ──────

    const Country(code: 'dz', name: 'Algeria',                   continent: Continent.africa, difficulty: Difficulty.advanced),
    const Country(code: 'ao', name: 'Angola',                    continent: Continent.africa, difficulty: Difficulty.advanced),
    const Country(code: 'bj', name: 'Benin',                     continent: Continent.africa, difficulty: Difficulty.expert),
    const Country(code: 'bw', name: 'Botswana',                  continent: Continent.africa, difficulty: Difficulty.advanced),
    const Country(code: 'bf', name: 'Burkina Faso',              continent: Continent.africa, difficulty: Difficulty.expert),
    const Country(code: 'bi', name: 'Burundi',                   continent: Continent.africa, difficulty: Difficulty.expert),
    const Country(code: 'cv', name: 'Cape Verde',                continent: Continent.africa, difficulty: Difficulty.expert),
    const Country(code: 'cm', name: 'Cameroon',                  continent: Continent.africa, difficulty: Difficulty.advanced),
    const Country(code: 'cf', name: 'Central African Republic',  continent: Continent.africa, difficulty: Difficulty.expert),
    const Country(code: 'td', name: 'Chad',                      continent: Continent.africa, difficulty: Difficulty.expert),
    const Country(code: 'km', name: 'Comoros',                   continent: Continent.africa, difficulty: Difficulty.expert),
    const Country(code: 'cg', name: 'Congo',                     continent: Continent.africa, difficulty: Difficulty.expert),
    const Country(code: 'cd', name: 'DR Congo',                  continent: Continent.africa, difficulty: Difficulty.advanced),
    const Country(code: 'dj', name: 'Djibouti',                  continent: Continent.africa, difficulty: Difficulty.expert),
    const Country(code: 'eg', name: 'Egypt',                     continent: Continent.africa, difficulty: Difficulty.beginner),
    const Country(code: 'gq', name: 'Equatorial Guinea',         continent: Continent.africa, difficulty: Difficulty.expert),
    const Country(code: 'er', name: 'Eritrea',                   continent: Continent.africa, difficulty: Difficulty.expert),
    const Country(code: 'sz', name: 'Eswatini',                  continent: Continent.africa, difficulty: Difficulty.expert),
    const Country(code: 'et', name: 'Ethiopia',                  continent: Continent.africa, difficulty: Difficulty.advanced),
    const Country(code: 'ga', name: 'Gabon',                     continent: Continent.africa, difficulty: Difficulty.expert),
    const Country(code: 'gm', name: 'Gambia',                    continent: Continent.africa, difficulty: Difficulty.expert),
    const Country(code: 'gh', name: 'Ghana',                     continent: Continent.africa, difficulty: Difficulty.advanced),
    const Country(code: 'gn', name: 'Guinea',                    continent: Continent.africa, difficulty: Difficulty.expert),
    const Country(code: 'gw', name: 'Guinea-Bissau',             continent: Continent.africa, difficulty: Difficulty.expert),
    const Country(code: 'ci', name: "Côte d'Ivoire",             continent: Continent.africa, difficulty: Difficulty.expert),
    const Country(code: 'ke', name: 'Kenya',                     continent: Continent.africa, difficulty: Difficulty.beginner),
    const Country(code: 'ls', name: 'Lesotho',                   continent: Continent.africa, difficulty: Difficulty.expert),
    const Country(code: 'lr', name: 'Liberia',                   continent: Continent.africa, difficulty: Difficulty.expert),
    const Country(code: 'ly', name: 'Libya',                     continent: Continent.africa, difficulty: Difficulty.advanced),
    const Country(code: 'mg', name: 'Madagascar',                continent: Continent.africa, difficulty: Difficulty.advanced),
    const Country(code: 'mw', name: 'Malawi',                    continent: Continent.africa, difficulty: Difficulty.expert),
    const Country(code: 'ml', name: 'Mali',                      continent: Continent.africa, difficulty: Difficulty.expert),
    const Country(code: 'mr', name: 'Mauritania',                continent: Continent.africa, difficulty: Difficulty.expert),
    const Country(code: 'mu', name: 'Mauritius',                 continent: Continent.africa, difficulty: Difficulty.expert),
    const Country(code: 'ma', name: 'Morocco',                   continent: Continent.africa, difficulty: Difficulty.beginner),
    const Country(code: 'mz', name: 'Mozambique',                continent: Continent.africa, difficulty: Difficulty.expert),
    const Country(code: 'na', name: 'Namibia',                   continent: Continent.africa, difficulty: Difficulty.advanced),
    const Country(code: 'ne', name: 'Niger',                     continent: Continent.africa, difficulty: Difficulty.expert),
    const Country(code: 'ng', name: 'Nigeria',                   continent: Continent.africa, difficulty: Difficulty.beginner),
    const Country(code: 'rw', name: 'Rwanda',                    continent: Continent.africa, difficulty: Difficulty.expert),
    const Country(code: 'st', name: 'São Tomé and Príncipe',     continent: Continent.africa, difficulty: Difficulty.expert),
    const Country(code: 'sn', name: 'Senegal',                   continent: Continent.africa, difficulty: Difficulty.advanced),
    const Country(code: 'sc', name: 'Seychelles',                continent: Continent.africa, difficulty: Difficulty.expert),
    const Country(code: 'sl', name: 'Sierra Leone',              continent: Continent.africa, difficulty: Difficulty.expert),
    const Country(code: 'so', name: 'Somalia',                   continent: Continent.africa, difficulty: Difficulty.advanced),
    const Country(code: 'za', name: 'South Africa',              continent: Continent.africa, difficulty: Difficulty.beginner),
    const Country(code: 'ss', name: 'South Sudan',               continent: Continent.africa, difficulty: Difficulty.advanced),
    const Country(code: 'sd', name: 'Sudan',                     continent: Continent.africa, difficulty: Difficulty.advanced),
    const Country(code: 'tz', name: 'Tanzania',                  continent: Continent.africa, difficulty: Difficulty.advanced),
    const Country(code: 'tg', name: 'Togo',                      continent: Continent.africa, difficulty: Difficulty.expert),
    const Country(code: 'tn', name: 'Tunisia',                   continent: Continent.africa, difficulty: Difficulty.advanced),
    const Country(code: 'ug', name: 'Uganda',                    continent: Continent.africa, difficulty: Difficulty.advanced),
    const Country(code: 'zm', name: 'Zambia',                    continent: Continent.africa, difficulty: Difficulty.advanced),
    const Country(code: 'zw', name: 'Zimbabwe',                  continent: Continent.africa, difficulty: Difficulty.advanced),

    // Africa territories
    const Country(code: 'eh', name: 'Western Sahara',            continent: Continent.africa, difficulty: Difficulty.expert),
    const Country(code: 're', name: 'Réunion',                   continent: Continent.africa, difficulty: Difficulty.expert),
    const Country(code: 'yt', name: 'Mayotte',                   continent: Continent.africa, difficulty: Difficulty.expert),

    // ── Asia (49 countries + territories) ────────

    const Country(code: 'af', name: 'Afghanistan',               continent: Continent.asia, difficulty: Difficulty.advanced),
    const Country(code: 'am', name: 'Armenia',                   continent: Continent.asia, difficulty: Difficulty.advanced),
    const Country(code: 'az', name: 'Azerbaijan',                continent: Continent.asia, difficulty: Difficulty.advanced),
    const Country(code: 'bh', name: 'Bahrain',                   continent: Continent.asia, difficulty: Difficulty.advanced),
    const Country(code: 'bd', name: 'Bangladesh',                continent: Continent.asia, difficulty: Difficulty.advanced),
    const Country(code: 'bt', name: 'Bhutan',                    continent: Continent.asia, difficulty: Difficulty.expert),
    const Country(code: 'bn', name: 'Brunei',                    continent: Continent.asia, difficulty: Difficulty.expert),
    const Country(code: 'kh', name: 'Cambodia',                  continent: Continent.asia, difficulty: Difficulty.advanced),
    const Country(code: 'cn', name: 'China',                     continent: Continent.asia, difficulty: Difficulty.beginner),
    const Country(code: 'cy', name: 'Cyprus',                    continent: Continent.asia, difficulty: Difficulty.advanced),
    const Country(code: 'ge', name: 'Georgia',                   continent: Continent.asia, difficulty: Difficulty.advanced),
    const Country(code: 'in', name: 'India',                     continent: Continent.asia, difficulty: Difficulty.beginner),
    const Country(code: 'id', name: 'Indonesia',                 continent: Continent.asia, difficulty: Difficulty.beginner),
    const Country(code: 'ir', name: 'Iran',                      continent: Continent.asia, difficulty: Difficulty.beginner),
    const Country(code: 'iq', name: 'Iraq',                      continent: Continent.asia, difficulty: Difficulty.advanced),
    const Country(code: 'il', name: 'Israel',                    continent: Continent.asia, difficulty: Difficulty.beginner),
    const Country(code: 'jp', name: 'Japan',                     continent: Continent.asia, difficulty: Difficulty.beginner),
    const Country(code: 'jo', name: 'Jordan',                    continent: Continent.asia, difficulty: Difficulty.advanced),
    const Country(code: 'kz', name: 'Kazakhstan',                continent: Continent.asia, difficulty: Difficulty.advanced),
    const Country(code: 'kw', name: 'Kuwait',                    continent: Continent.asia, difficulty: Difficulty.advanced),
    const Country(code: 'kg', name: 'Kyrgyzstan',                continent: Continent.asia, difficulty: Difficulty.expert),
    const Country(code: 'la', name: 'Laos',                      continent: Continent.asia, difficulty: Difficulty.expert),
    const Country(code: 'lb', name: 'Lebanon',                   continent: Continent.asia, difficulty: Difficulty.advanced),
    const Country(code: 'my', name: 'Malaysia',                  continent: Continent.asia, difficulty: Difficulty.beginner),
    const Country(code: 'mv', name: 'Maldives',                  continent: Continent.asia, difficulty: Difficulty.expert),
    const Country(code: 'mn', name: 'Mongolia',                  continent: Continent.asia, difficulty: Difficulty.advanced),
    const Country(code: 'mm', name: 'Myanmar',                   continent: Continent.asia, difficulty: Difficulty.advanced),
    const Country(code: 'np', name: 'Nepal',                     continent: Continent.asia, difficulty: Difficulty.advanced),
    const Country(code: 'kp', name: 'North Korea',               continent: Continent.asia, difficulty: Difficulty.advanced),
    const Country(code: 'om', name: 'Oman',                      continent: Continent.asia, difficulty: Difficulty.advanced),
    const Country(code: 'pk', name: 'Pakistan',                  continent: Continent.asia, difficulty: Difficulty.beginner),
    const Country(code: 'ps', name: 'Palestine',                 continent: Continent.asia, difficulty: Difficulty.advanced),
    const Country(code: 'ph', name: 'Philippines',               continent: Continent.asia, difficulty: Difficulty.beginner),
    const Country(code: 'qa', name: 'Qatar',                     continent: Continent.asia, difficulty: Difficulty.advanced),
    const Country(code: 'sa', name: 'Saudi Arabia',              continent: Continent.asia, difficulty: Difficulty.beginner),
    const Country(code: 'sg', name: 'Singapore',                 continent: Continent.asia, difficulty: Difficulty.beginner),
    const Country(code: 'kr', name: 'South Korea',               continent: Continent.asia, difficulty: Difficulty.beginner),
    const Country(code: 'lk', name: 'Sri Lanka',                 continent: Continent.asia, difficulty: Difficulty.advanced),
    const Country(code: 'sy', name: 'Syria',                     continent: Continent.asia, difficulty: Difficulty.advanced),
    const Country(code: 'tw', name: 'Taiwan',                    continent: Continent.asia, difficulty: Difficulty.advanced),
    const Country(code: 'tj', name: 'Tajikistan',                continent: Continent.asia, difficulty: Difficulty.expert),
    const Country(code: 'th', name: 'Thailand',                  continent: Continent.asia, difficulty: Difficulty.beginner),
    const Country(code: 'tl', name: 'Timor-Leste',               continent: Continent.asia, difficulty: Difficulty.expert),
    const Country(code: 'tr', name: 'Turkey',                    continent: Continent.asia, difficulty: Difficulty.beginner),
    const Country(code: 'tm', name: 'Turkmenistan',              continent: Continent.asia, difficulty: Difficulty.expert),
    const Country(code: 'ae', name: 'United Arab Emirates',      continent: Continent.asia, difficulty: Difficulty.beginner),
    const Country(code: 'uz', name: 'Uzbekistan',                continent: Continent.asia, difficulty: Difficulty.expert),
    const Country(code: 'vn', name: 'Vietnam',                   continent: Continent.asia, difficulty: Difficulty.beginner),
    const Country(code: 'ye', name: 'Yemen',                     continent: Continent.asia, difficulty: Difficulty.advanced),

    // Asia territories
    const Country(code: 'hk', name: 'Hong Kong',                 continent: Continent.asia, difficulty: Difficulty.advanced),
    const Country(code: 'mo', name: 'Macau',                     continent: Continent.asia, difficulty: Difficulty.expert),

    // ── Europe (51 countries + territories) ──────

    const Country(code: 'al', name: 'Albania',                   continent: Continent.europe, difficulty: Difficulty.advanced),
    const Country(code: 'ad', name: 'Andorra',                   continent: Continent.europe, difficulty: Difficulty.expert),
    const Country(code: 'at', name: 'Austria',                   continent: Continent.europe, difficulty: Difficulty.beginner),
    const Country(code: 'by', name: 'Belarus',                   continent: Continent.europe, difficulty: Difficulty.advanced),
    const Country(code: 'be', name: 'Belgium',                   continent: Continent.europe, difficulty: Difficulty.beginner),
    const Country(code: 'ba', name: 'Bosnia and Herzegovina',    continent: Continent.europe, difficulty: Difficulty.advanced),
    const Country(code: 'bg', name: 'Bulgaria',                  continent: Continent.europe, difficulty: Difficulty.advanced),
    const Country(code: 'hr', name: 'Croatia',                   continent: Continent.europe, difficulty: Difficulty.advanced),
    const Country(code: 'cz', name: 'Czech Republic',            continent: Continent.europe, difficulty: Difficulty.advanced),
    const Country(code: 'dk', name: 'Denmark',                   continent: Continent.europe, difficulty: Difficulty.beginner),
    const Country(code: 'ee', name: 'Estonia',                   continent: Continent.europe, difficulty: Difficulty.advanced),
    const Country(code: 'fi', name: 'Finland',                   continent: Continent.europe, difficulty: Difficulty.beginner),
    const Country(code: 'fr', name: 'France',                    continent: Continent.europe, difficulty: Difficulty.beginner),
    const Country(code: 'de', name: 'Germany',                   continent: Continent.europe, difficulty: Difficulty.beginner),
    const Country(code: 'gr', name: 'Greece',                    continent: Continent.europe, difficulty: Difficulty.beginner),
    const Country(code: 'hu', name: 'Hungary',                   continent: Continent.europe, difficulty: Difficulty.advanced),
    const Country(code: 'is', name: 'Iceland',                   continent: Continent.europe, difficulty: Difficulty.advanced),
    const Country(code: 'ie', name: 'Ireland',                   continent: Continent.europe, difficulty: Difficulty.beginner),
    const Country(code: 'it', name: 'Italy',                     continent: Continent.europe, difficulty: Difficulty.beginner),
    const Country(code: 'xk', name: 'Kosovo',                    continent: Continent.europe, difficulty: Difficulty.expert),
    const Country(code: 'lv', name: 'Latvia',                    continent: Continent.europe, difficulty: Difficulty.advanced),
    const Country(code: 'li', name: 'Liechtenstein',             continent: Continent.europe, difficulty: Difficulty.expert),
    const Country(code: 'lt', name: 'Lithuania',                 continent: Continent.europe, difficulty: Difficulty.advanced),
    const Country(code: 'lu', name: 'Luxembourg',                continent: Continent.europe, difficulty: Difficulty.advanced),
    const Country(code: 'mt', name: 'Malta',                     continent: Continent.europe, difficulty: Difficulty.expert),
    const Country(code: 'md', name: 'Moldova',                   continent: Continent.europe, difficulty: Difficulty.expert),
    const Country(code: 'mc', name: 'Monaco',                    continent: Continent.europe, difficulty: Difficulty.expert),
    const Country(code: 'me', name: 'Montenegro',                continent: Continent.europe, difficulty: Difficulty.expert),
    const Country(code: 'nl', name: 'Netherlands',               continent: Continent.europe, difficulty: Difficulty.beginner),
    const Country(code: 'mk', name: 'North Macedonia',           continent: Continent.europe, difficulty: Difficulty.expert),
    const Country(code: 'no', name: 'Norway',                    continent: Continent.europe, difficulty: Difficulty.beginner),
    const Country(code: 'pl', name: 'Poland',                    continent: Continent.europe, difficulty: Difficulty.beginner),
    const Country(code: 'pt', name: 'Portugal',                  continent: Continent.europe, difficulty: Difficulty.beginner),
    const Country(code: 'ro', name: 'Romania',                   continent: Continent.europe, difficulty: Difficulty.advanced),
    const Country(code: 'ru', name: 'Russia',                    continent: Continent.europe, difficulty: Difficulty.beginner),
    const Country(code: 'sm', name: 'San Marino',                continent: Continent.europe, difficulty: Difficulty.expert),
    const Country(code: 'rs', name: 'Serbia',                    continent: Continent.europe, difficulty: Difficulty.advanced),
    const Country(code: 'sk', name: 'Slovakia',                  continent: Continent.europe, difficulty: Difficulty.advanced),
    const Country(code: 'si', name: 'Slovenia',                  continent: Continent.europe, difficulty: Difficulty.advanced),
    const Country(code: 'es', name: 'Spain',                     continent: Continent.europe, difficulty: Difficulty.beginner),
    const Country(code: 'se', name: 'Sweden',                    continent: Continent.europe, difficulty: Difficulty.beginner),
    const Country(code: 'ch', name: 'Switzerland',               continent: Continent.europe, difficulty: Difficulty.beginner),
    const Country(code: 'ua', name: 'Ukraine',                   continent: Continent.europe, difficulty: Difficulty.beginner),
    const Country(code: 'gb', name: 'United Kingdom',            continent: Continent.europe, difficulty: Difficulty.beginner),
    const Country(code: 'va', name: 'Vatican City',              continent: Continent.europe, difficulty: Difficulty.expert),

    // Europe territories
    const Country(code: 'gi', name: 'Gibraltar',                 continent: Continent.europe, difficulty: Difficulty.expert),
    const Country(code: 'je', name: 'Jersey',                    continent: Continent.europe, difficulty: Difficulty.expert),
    const Country(code: 'gg', name: 'Guernsey',                  continent: Continent.europe, difficulty: Difficulty.expert),
    const Country(code: 'im', name: 'Isle of Man',               continent: Continent.europe, difficulty: Difficulty.expert),
    const Country(code: 'fo', name: 'Faroe Islands',             continent: Continent.europe, difficulty: Difficulty.expert),
    const Country(code: 'ax', name: 'Åland Islands',             continent: Continent.europe, difficulty: Difficulty.expert),

    // ── Americas (35 countries + territories) ────

    const Country(code: 'ag', name: 'Antigua and Barbuda',       continent: Continent.americas, difficulty: Difficulty.expert),
    const Country(code: 'ar', name: 'Argentina',                 continent: Continent.americas, difficulty: Difficulty.beginner),
    const Country(code: 'bs', name: 'Bahamas',                   continent: Continent.americas, difficulty: Difficulty.expert),
    const Country(code: 'bb', name: 'Barbados',                  continent: Continent.americas, difficulty: Difficulty.expert),
    const Country(code: 'bz', name: 'Belize',                    continent: Continent.americas, difficulty: Difficulty.expert),
    const Country(code: 'bo', name: 'Bolivia',                   continent: Continent.americas, difficulty: Difficulty.advanced),
    const Country(code: 'br', name: 'Brazil',                    continent: Continent.americas, difficulty: Difficulty.beginner),
    const Country(code: 'ca', name: 'Canada',                    continent: Continent.americas, difficulty: Difficulty.beginner),
    const Country(code: 'cl', name: 'Chile',                     continent: Continent.americas, difficulty: Difficulty.beginner),
    const Country(code: 'co', name: 'Colombia',                  continent: Continent.americas, difficulty: Difficulty.beginner),
    const Country(code: 'cr', name: 'Costa Rica',                continent: Continent.americas, difficulty: Difficulty.advanced),
    const Country(code: 'cu', name: 'Cuba',                      continent: Continent.americas, difficulty: Difficulty.beginner),
    const Country(code: 'dm', name: 'Dominica',                  continent: Continent.americas, difficulty: Difficulty.expert),
    const Country(code: 'do', name: 'Dominican Republic',        continent: Continent.americas, difficulty: Difficulty.advanced),
    const Country(code: 'ec', name: 'Ecuador',                   continent: Continent.americas, difficulty: Difficulty.advanced),
    const Country(code: 'sv', name: 'El Salvador',               continent: Continent.americas, difficulty: Difficulty.expert),
    const Country(code: 'gd', name: 'Grenada',                   continent: Continent.americas, difficulty: Difficulty.expert),
    const Country(code: 'gt', name: 'Guatemala',                 continent: Continent.americas, difficulty: Difficulty.expert),
    const Country(code: 'gy', name: 'Guyana',                    continent: Continent.americas, difficulty: Difficulty.expert),
    const Country(code: 'ht', name: 'Haiti',                     continent: Continent.americas, difficulty: Difficulty.expert),
    const Country(code: 'hn', name: 'Honduras',                  continent: Continent.americas, difficulty: Difficulty.expert),
    const Country(code: 'jm', name: 'Jamaica',                   continent: Continent.americas, difficulty: Difficulty.advanced),
    const Country(code: 'mx', name: 'Mexico',                    continent: Continent.americas, difficulty: Difficulty.beginner),
    const Country(code: 'ni', name: 'Nicaragua',                 continent: Continent.americas, difficulty: Difficulty.expert),
    const Country(code: 'pa', name: 'Panama',                    continent: Continent.americas, difficulty: Difficulty.expert),
    const Country(code: 'py', name: 'Paraguay',                  continent: Continent.americas, difficulty: Difficulty.expert),
    const Country(code: 'pe', name: 'Peru',                      continent: Continent.americas, difficulty: Difficulty.advanced),
    const Country(code: 'kn', name: 'Saint Kitts and Nevis',     continent: Continent.americas, difficulty: Difficulty.expert),
    const Country(code: 'lc', name: 'Saint Lucia',               continent: Continent.americas, difficulty: Difficulty.expert),
    const Country(code: 'vc', name: 'St. Vincent & Grenadines',  continent: Continent.americas, difficulty: Difficulty.expert),
    const Country(code: 'sr', name: 'Suriname',                  continent: Continent.americas, difficulty: Difficulty.expert),
    const Country(code: 'tt', name: 'Trinidad and Tobago',       continent: Continent.americas, difficulty: Difficulty.expert),
    const Country(code: 'us', name: 'United States',             continent: Continent.americas, difficulty: Difficulty.beginner),
    const Country(code: 'uy', name: 'Uruguay',                   continent: Continent.americas, difficulty: Difficulty.advanced),
    const Country(code: 've', name: 'Venezuela',                 continent: Continent.americas, difficulty: Difficulty.advanced),

    // Americas territories
    const Country(code: 'pr', name: 'Puerto Rico',               continent: Continent.americas, difficulty: Difficulty.advanced),
    const Country(code: 'vi', name: 'U.S. Virgin Islands',       continent: Continent.americas, difficulty: Difficulty.expert),
    const Country(code: 'ky', name: 'Cayman Islands',            continent: Continent.americas, difficulty: Difficulty.expert),
    const Country(code: 'jm', name: 'Jamaica',                   continent: Continent.americas, difficulty: Difficulty.advanced),
    const Country(code: 'gp', name: 'Guadeloupe',                continent: Continent.americas, difficulty: Difficulty.expert),
    const Country(code: 'mq', name: 'Martinique',                continent: Continent.americas, difficulty: Difficulty.expert),
    const Country(code: 'aw', name: 'Aruba',                     continent: Continent.americas, difficulty: Difficulty.expert),
    const Country(code: 'bq', name: 'Caribbean Netherlands',     continent: Continent.americas, difficulty: Difficulty.expert),
    const Country(code: 'cw', name: 'Curaçao',                   continent: Continent.americas, difficulty: Difficulty.expert),
    const Country(code: 'sx', name: 'Sint Maarten',              continent: Continent.americas, difficulty: Difficulty.expert),
    const Country(code: 'tc', name: 'Turks and Caicos Islands',  continent: Continent.americas, difficulty: Difficulty.expert),
    const Country(code: 'vg', name: 'British Virgin Islands',    continent: Continent.americas, difficulty: Difficulty.expert),
    const Country(code: 'ai', name: 'Anguilla',                  continent: Continent.americas, difficulty: Difficulty.expert),
    const Country(code: 'ms', name: 'Montserrat',                continent: Continent.americas, difficulty: Difficulty.expert),
    const Country(code: 'fk', name: 'Falkland Islands',          continent: Continent.americas, difficulty: Difficulty.expert),
    const Country(code: 'gf', name: 'French Guiana',             continent: Continent.americas, difficulty: Difficulty.expert),
    const Country(code: 'pm', name: 'Saint Pierre and Miquelon', continent: Continent.americas, difficulty: Difficulty.expert),

    // ── Oceania (14 countries + territories) ─────

    const Country(code: 'au', name: 'Australia',                 continent: Continent.oceania, difficulty: Difficulty.beginner),
    const Country(code: 'fj', name: 'Fiji',                      continent: Continent.oceania, difficulty: Difficulty.advanced),
    const Country(code: 'ki', name: 'Kiribati',                  continent: Continent.oceania, difficulty: Difficulty.expert),
    const Country(code: 'mh', name: 'Marshall Islands',          continent: Continent.oceania, difficulty: Difficulty.expert),
    const Country(code: 'fm', name: 'Micronesia',                continent: Continent.oceania, difficulty: Difficulty.expert),
    const Country(code: 'nr', name: 'Nauru',                     continent: Continent.oceania, difficulty: Difficulty.expert),
    const Country(code: 'nz', name: 'New Zealand',               continent: Continent.oceania, difficulty: Difficulty.beginner),
    const Country(code: 'pw', name: 'Palau',                     continent: Continent.oceania, difficulty: Difficulty.expert),
    const Country(code: 'pg', name: 'Papua New Guinea',          continent: Continent.oceania, difficulty: Difficulty.advanced),
    const Country(code: 'ws', name: 'Samoa',                     continent: Continent.oceania, difficulty: Difficulty.expert),
    const Country(code: 'sb', name: 'Solomon Islands',           continent: Continent.oceania, difficulty: Difficulty.expert),
    const Country(code: 'to', name: 'Tonga',                     continent: Continent.oceania, difficulty: Difficulty.expert),
    const Country(code: 'tv', name: 'Tuvalu',                    continent: Continent.oceania, difficulty: Difficulty.expert),
    const Country(code: 'vu', name: 'Vanuatu',                   continent: Continent.oceania, difficulty: Difficulty.expert),

    // Oceania territories
    const Country(code: 'nc', name: 'New Caledonia',             continent: Continent.oceania, difficulty: Difficulty.expert),
    const Country(code: 'pf', name: 'French Polynesia',          continent: Continent.oceania, difficulty: Difficulty.expert),
    const Country(code: 'gu', name: 'Guam',                      continent: Continent.oceania, difficulty: Difficulty.expert),
    const Country(code: 'mp', name: 'Northern Mariana Islands',  continent: Continent.oceania, difficulty: Difficulty.expert),
    const Country(code: 'as', name: 'American Samoa',            continent: Continent.oceania, difficulty: Difficulty.expert),
    const Country(code: 'ck', name: 'Cook Islands',              continent: Continent.oceania, difficulty: Difficulty.expert),
    const Country(code: 'nu', name: 'Niue',                      continent: Continent.oceania, difficulty: Difficulty.expert),
    const Country(code: 'tk', name: 'Tokelau',                   continent: Continent.oceania, difficulty: Difficulty.expert),
    const Country(code: 'wf', name: 'Wallis and Futuna',         continent: Continent.oceania, difficulty: Difficulty.expert),
    const Country(code: 'nf', name: 'Norfolk Island',            continent: Continent.oceania, difficulty: Difficulty.expert),
    const Country(code: 'cx', name: 'Christmas Island',          continent: Continent.oceania, difficulty: Difficulty.expert),
    const Country(code: 'cc', name: 'Cocos Islands',             continent: Continent.oceania, difficulty: Difficulty.expert),
    const Country(code: 'pn', name: 'Pitcairn Islands',          continent: Continent.oceania, difficulty: Difficulty.expert),
  ];

  // ── Filtered getters ─────────────────────────

  /// All countries for a specific continent
  static List<Country> byContinent(Continent continent) {
    if (continent == Continent.world) return all;
    return all.where((c) => c.continent == continent).toList();
  }

  /// Countries filtered by difficulty
  static List<Country> byDifficulty(Difficulty difficulty) {
    switch (difficulty) {
      case Difficulty.beginner:
        // Beginner sees only beginner-tagged countries
        return all.where((c) => c.difficulty == Difficulty.beginner).toList();
      case Difficulty.advanced:
        // Advanced sees beginner + advanced
        return all
            .where((c) =>
                c.difficulty == Difficulty.beginner ||
                c.difficulty == Difficulty.advanced)
            .toList();
      case Difficulty.expert:
        // Expert sees all
        return all;
    }
  }

  /// Countries by continent AND difficulty
  static List<Country> byContinentAndDifficulty(
    Continent continent,
    Difficulty difficulty,
  ) {
    final continentList = byContinent(continent);
    switch (difficulty) {
      case Difficulty.beginner:
        return continentList
            .where((c) => c.difficulty == Difficulty.beginner)
            .toList();
      case Difficulty.advanced:
        return continentList
            .where((c) =>
                c.difficulty == Difficulty.beginner ||
                c.difficulty == Difficulty.advanced)
            .toList();
      case Difficulty.expert:
        return continentList;
    }
  }

  /// Get a country by ISO code
  static Country? byCode(String code) {
    try {
      return all.firstWhere((c) => c.code == code);
    } catch (_) {
      return null;
    }
  }

  /// Total count per continent
  static int countByContinent(Continent continent) {
    return byContinent(continent).length;
  }

  /// Asset path for a given country code
  static String flagAsset(String code) {
    return 'assets/flags/${code.toLowerCase()}.webp';
  }
}
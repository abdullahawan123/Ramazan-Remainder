class AppConstants {
  // App Info
  static const String appName = 'Ramadan Companion';
  static const String appVersion = '1.0.0';

  // Prayer Names
  static const List<String> prayerNames = [
    'Fajr',
    'Sunrise',
    'Dhuhr',
    'Asr',
    'Maghrib',
    'Isha',
  ];

  // Hijri Months
  static const List<String> hijriMonths = [
    'Muharram',
    'Safar',
    'Rabi al-Awwal',
    'Rabi al-Thani',
    'Jumada al-Awwal',
    'Jumada al-Thani',
    'Rajab',
    'Sha\'ban',
    'Ramadan',
    'Shawwal',
    'Dhul Qa\'dah',
    'Dhul Hijjah',
  ];

  // Duas Collections
  static const List<Map<String, String>> morningDuas = [
    {
      'title': 'Upon Waking Up',
      'arabic':
          'الْحَمْدُ لِلَّهِ الَّذِي أَحْيَانَا بَعْدَ مَا أَمَاتَنَا وَإِلَيْهِ النُّشُورُ',
      'transliteration':
          'Alhamdu lillahil-ladhi ahyana ba\'da ma amatana wa-ilayhin-nushur',
      'translation':
          'All praise is for Allah who gave us life after having taken it from us and unto Him is the resurrection.',
    },
    {
      'title': 'Morning Dua',
      'arabic':
          'اللَّهُمَّ بِكَ أَصْبَحْنَا وَبِكَ أَمْسَيْنَا وَبِكَ نَحْيَا وَبِكَ نَمُوتُ وَإِلَيْكَ النُّشُورُ',
      'transliteration':
          'Allahumma bika asbahna wa bika amsayna wa bika nahya wa bika namutu wa-ilaykan-nushur',
      'translation':
          'O Allah, by Your leave we have reached the morning and by Your leave we have reached the evening, by Your leave we live and die and unto You is our return.',
    },
  ];

  static const List<Map<String, String>> breakingFastDuas = [
    {
      'title': 'Breaking Fast (Iftar)',
      'arabic':
          'اللَّهُمَّ اِنِّى لَكَ صُمْتُ وَبِكَ آمَنْتُ وَعَلَيْكَ تَوَكَّلْتُ وَعَلَى رِزْقِكَ اَفْطَرْتُ',
      'transliteration':
          'Allahumma inni laka sumtu wa bika amantu wa alaika tawakkaltu wa ala rizq-ika-aftartu',
      'translation':
          'O Allah! I fasted for You and I believe in You and I put my trust in You and I break my fast with Your sustenance.',
    },
    {
      'title': 'After Breaking Fast',
      'arabic':
          'ذَهَبَ الظَّمَأُ وَابْتَلَّتِ الْعُرُوقُ وَثَبَتَ الأَجْرُ إِنْ شَاءَ اللَّهُ',
      'transliteration':
          'Dhahaba az-zama\'u wab-tallatil \'uruqu wa thabatal ajru in sha Allah',
      'translation':
          'The thirst is gone, the veins are quenched, and the reward is confirmed, if Allah wills.',
    },
  ];

  static const List<Map<String, String>> eveningDuas = [
    {
      'title': 'Evening Dua',
      'arabic':
          'اللَّهُمَّ بِكَ أَمْسَيْنَا وَبِكَ أَصْبَحْنَا وَبِكَ نَحْيَا وَبِكَ نَمُوتُ وَإِلَيْكَ الْمَصِيرُ',
      'transliteration':
          'Allahumma bika amsayna wa bika asbahna wa bika nahya wa bika namutu wa ilaykal masir',
      'translation':
          'O Allah, by Your leave we have reached the evening and by Your leave we have reached the morning, by Your leave we live and die and unto You is the return.',
    },
  ];

  static const List<Map<String, String>> afterPrayerDuas = [
    {
      'title': 'After Prayer',
      'arabic':
          'سُبْحَانَ اللَّهِ وَالْحَمْدُ لِلَّهِ وَلَا إِلَهَ إِلَّا اللَّهُ وَاللَّهُ أَكْبَرُ',
      'transliteration':
          'SubhanAllahi walhamdu lillahi wa la ilaha illallahu wallahu akbar',
      'translation':
          'Glory be to Allah, and praise be to Allah, and there is no god but Allah, and Allah is the Greatest.',
    },
    {
      'title': 'Sayyidul Istighfar',
      'arabic':
          'اللَّهُمَّ أَنْتَ رَبِّي لَا إِلَهَ إِلَّا أَنْتَ خَلَقْتَنِي وَأَنَا عَبْدُكَ',
      'transliteration':
          'Allahumma anta rabbi la ilaha illa anta khalaqtani wa ana abduk',
      'translation':
          'O Allah, You are my Lord, there is no god but You. You created me and I am Your servant.',
    },
  ];

  // Ramadan Facts
  static const List<String> ramadanFacts = [
    'The word "Ramadan" comes from the Arabic root "ramida" meaning intense scorching heat.',
    'Laylat al-Qadr (Night of Power) is better than a thousand months of worship.',
    'The Quran was first revealed to Prophet Muhammad (SAW) during Ramadan.',
    'Fasting during Ramadan is one of the Five Pillars of Islam.',
    'Suhoor (pre-dawn meal) is a blessed meal that provides energy for the day of fasting.',
    'The month of Ramadan has 29 or 30 days, depending on the moon sighting.',
    'Breaking fast with dates is a Sunnah of Prophet Muhammad (SAW).',
    'The gates of Heaven are open and gates of Hell are closed during Ramadan.',
    'Eid al-Fitr marks the end of Ramadan and is a day of celebration.',
    'Muslims worldwide give Zakat al-Fitr at the end of Ramadan.',
  ];

  // Tasbeeh options
  static const List<Map<String, dynamic>> tasbeehOptions = [
    {'name': 'SubhanAllah', 'arabic': 'سُبْحَانَ اللَّهِ', 'count': 33},
    {'name': 'Alhamdulillah', 'arabic': 'الْحَمْدُ لِلَّهِ', 'count': 33},
    {'name': 'Allahu Akbar', 'arabic': 'اللَّهُ أَكْبَرُ', 'count': 34},
    {
      'name': 'La ilaha illallah',
      'arabic': 'لَا إِلَهَ إِلَّا اللَّهُ',
      'count': 100
    },
    {'name': 'Astaghfirullah', 'arabic': 'أَسْتَغْفِرُ اللَّهَ', 'count': 100},
    {
      'name': 'Salawat',
      'arabic': 'اللَّهُمَّ صَلِّ عَلَى مُحَمَّدٍ',
      'count': 100
    },
  ];

  // Calculation methods
  static const List<String> calculationMethods = [
    'Muslim World League',
    'Egyptian Authority',
    'University of Islamic Sciences, Karachi',
    'ISNA (North America)',
    'Umm al-Qura University, Makkah',
    'Dubai',
    'Kuwait',
    'Qatar',
    'Turkey',
  ];
}

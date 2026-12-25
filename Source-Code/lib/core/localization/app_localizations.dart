import 'package:material_ui/material_ui.dart';

/// Metadata for each supported language in Picora.
class AppLanguageInfo {
  const AppLanguageInfo({
    required this.code,
    required this.englishName,
    required this.nativeName,
    required this.region,
  });

  final String code;
  final String englishName;
  final String nativeName;
  final String region;
}

/// Complete offline localization catalog supporting English (en), Tamil (ta), and Hindi (hi).
class AppLocalizations {
  const AppLocalizations(this.languageCode);

  final String languageCode;

  static const List<AppLanguageInfo> supportedLanguages = [
    AppLanguageInfo(
      code: 'en',
      englishName: 'English',
      nativeName: 'English',
      region: 'International',
    ),
    AppLanguageInfo(
      code: 'ta',
      englishName: 'Tamil',
      nativeName: 'தமிழ்',
      region: 'தமிழ்நாடு · இந்தியா',
    ),
    AppLanguageInfo(
      code: 'hi',
      englishName: 'Hindi',
      nativeName: 'हिन्दी',
      region: 'भारत',
    ),
  ];

  static const List<Locale> supportedLocales = [
    Locale('en'),
    Locale('ta'),
    Locale('hi'),
  ];

  static AppLanguageInfo infoFor(String code) => supportedLanguages.firstWhere(
        (l) => l.code == code,
        orElse: () => supportedLanguages.first,
      );

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static AppLocalizations of(BuildContext context) =>
      Localizations.of<AppLocalizations>(context, AppLocalizations) ??
      const AppLocalizations('en');

  bool get isTamil => languageCode == 'ta';
  bool get isHindi => languageCode == 'hi';

  String _pick(String en, String ta, String hi) => switch (languageCode) {
        'ta' => ta,
        'hi' => hi,
        _ => en,
      };

  // --- Global & Navigation ---
  String get tagline => _pick(
        'Curate light. Keep every moment.',
        'ஒளியைத் தேர்ந்தெடுக்கவும். ஒவ்வொரு தருணத்தையும் பாதுகாக்கவும்.',
        'रोशनी संजोएं। हर पल को सहेजें।',
      );
  String get navHome => _pick('Home', 'முகப்பு', 'होम');
  String get navExplore => _pick('Explore', 'ஆராய்க', 'खोजें');
  String get navMap => _pick('Map', 'வரைபடம்', 'मैप');
  String get navSaved => _pick('Saved', 'சேமித்தவை', 'सहेजे गए');
  String get navProfile => _pick('Profile', 'சுயவிவரம்', 'प्रोफ़ाइल');

  String get cancel => _pick('Cancel', 'ரத்து', 'रद्द करें');
  String get edit => _pick('Edit', 'திருத்து', 'संपादित करें');
  String get clear => _pick('Clear', 'அழி', 'साफ़ करें');
  String get clearAll => _pick('Clear all', 'அனைத்தையும் அழி', 'सभी हटाएं');
  String get details => _pick('Details', 'விவரங்கள்', 'विवरण');
  String get view => _pick('View', 'பார்க்க', 'देखें');
  String get newLabel => _pick('New', 'புதியது', 'नया');
  String get active => _pick('ACTIVE', 'செயலில்', 'सक्रिय');
  String get undo => _pick('Undo', 'மீட்டமை', 'पूर्ववत');
  String get saveChanges => _pick('Save Changes', 'மாற்றங்களைச் சேமி', 'बदलाव सहेजें');
  String get addPhoto => _pick('Add photo', 'புகைப்படம் சேர்', 'फ़ोटो जोड़ें');

  // --- Splash ---
  String get tapToContinue => _pick(
        'TAP ANYWHERE TO CONTINUE',
        'தொடர எங்கும் தட்டவும்',
        'जारी रखने के लिए कहीं भी टैप करें',
      );

  // --- Auth (Login & Sign Up) ---
  String get welcomeBack => _pick('Welcome back', 'மீண்டும் வருக', 'वापसी पर स्वागत है');
  String get loginSubtitle => _pick(
        'Log in to access your Picora visual journal.',
        'உங்கள் பிகோரா காட்சி நாட்குறிப்பை அணுக உள்நுழையவும்.',
        'अपनी पिकोरा विज़ुअल डायरी खोलने के लिए लॉग इन करें।',
      );
  String get logIn => _pick('Log In', 'உள்நுழைக', 'लॉग इन');
  String get signUp => _pick('Sign Up', 'பதிவு செய்க', 'साइन अप');
  String get logOut => _pick('Log Out', 'வெளியேறு', 'लॉग आउट');
  String get fullName => _pick('Full name', 'முழுப் பெயர்', 'पूरा नाम');
  String get emailAddress => _pick('Email address', 'மின்னஞ்சல் முகவரி', 'ईमेल पता');
  String get password => _pick('Password', 'கடவுச்சொல்', 'पासवर्ड');
  String get confirmPassword =>
      _pick('Confirm password', 'கடவுச்சொல்லை உறுதி செய்க', 'पासवर्ड की पुष्टि करें');
  String get rememberMe => _pick('Remember me', 'என்னை நினைவில் கொள்', 'मुझे याद रखें');
  String get forgotPassword =>
      _pick('Forgot password?', 'கடவுச்சொல் மறந்ததா?', 'पासवर्ड भूल गए?');
  String get forgotPasswordTitle =>
      _pick('Forgot password', 'கடவுச்சொல் மீட்டமைப்பு', 'पासवर्ड रीसेट');
  String get forgotPasswordBody => _pick(
        'Enter the email linked to your account and we will send a password reset link.',
        'உங்கள் கணக்குடன் இணைந்த மின்னஞ்சலை உள்ளிடவும், மீட்டமைப்பு இணைப்பு அனுப்புவோம்.',
        'अपने खाते से जुड़ा ईमेल दर्ज करें, हम रीसेट लिंक भेज देंगे।',
      );
  String get sendResetLink =>
      _pick('Send reset link', 'மீட்டமைப்பு இணைப்பு அனுப்பு', 'रीसेट लिंक भेजें');
  String get fillDemoAccount =>
      _pick('Fill demo account', 'மாதிரி கணக்கை நிரப்பு', 'डेमो खाता भरें');
  String get orContinueWith =>
      _pick('OR CONTINUE WITH', 'அல்லது இதன் மூலம் தொடரவும்', 'या इसके साथ जारी रखें');
  String get dontHaveAccount => _pick(
        'Don\'t have an account?',
        'கணக்கு இல்லையா?',
        'खाता नहीं है?',
      );
  String get alreadyHaveAccount => _pick(
        'Already have an account?',
        'ஏற்கனவே கணக்கு உள்ளதா?',
        'पहले से खाता है?',
      );
  String get createYourAccount => _pick(
        'Create your account',
        'உங்கள் கணக்கை உருவாக்குங்கள்',
        'अपना खाता बनाएं',
      );
  String get createAccountBtn =>
      _pick('Create Account', 'கணக்கை உருவாக்கு', 'खाता बनाएं');
  String get signupSubtitle => _pick(
        'Join Picora and start curating your private photo journal.',
        'பிகோராவில் இணைந்து உங்கள் தனிப்பட்ட புகைப்படத் தொகுப்பை உருவாக்குங்கள்.',
        'पिकोरा से जुड़ें और अपनी निजी फ़ोटो डायरी बनाना शुरू करें।',
      );
  String get backToLogin =>
      _pick('Back to Log In', 'உள்நுழைவுக்குத் திரும்பு', 'लॉग इन पर वापस जाएं');
  String get accountCreated =>
      _pick('Account Created!', 'கணக்கு உருவாக்கப்பட்டது!', 'खाता बन गया!');
  String get enterPicora =>
      _pick('Enter Picora', 'பிகோராவில் நுழைக', 'पिकोरा में प्रवेश करें');
  String get stepDetails => _pick('Details', 'விவரங்கள்', 'विवरण');
  String get stepConfirm => _pick('Confirm', 'உறுதி', 'पुष्टि');

  // --- Auth Validation Messages ---
  String get errNameRequired =>
      _pick('Full name is required', 'முழுப் பெயர் அவசியம்', 'पूरा नाम आवश्यक है');
  String get errNameShort => _pick(
        'Enter at least 2 characters',
        'குறைந்தது 2 எழுத்துகள் உள்ளிடவும்',
        'कम से कम 2 अक्षर दर्ज करें',
      );
  String get errEmailRequired =>
      _pick('Email address is required', 'மின்னஞ்சல் அவசியம்', 'ईमेल पता आवश्यक है');
  String get errEmailInvalid => _pick(
        'Enter a valid email address (e.g. name@domain.com)',
        'சரியான மின்னஞ்சல் முகவரியை உள்ளிடவும்',
        'मान्य ईमेल पता दर्ज करें (जैसे name@domain.com)',
      );
  String get errPasswordRequired =>
      _pick('Password is required', 'கடவுச்சொல் அவசியம்', 'पासवर्ड आवश्यक है');
  String get errPasswordShort => _pick(
        'Password must be at least 8 characters',
        'கடவுச்சொல் குறைந்தது 8 எழுத்துகளாக இருக்க வேண்டும்',
        'पासवर्ड कम से कम 8 अक्षरों का होना चाहिए',
      );
  String get errPasswordComplexity => _pick(
        'Include at least one letter and one number',
        'குறைந்தது ஒரு எழுத்தும் ஒரு எண்ணும் இருக்க வேண்டும்',
        'कम से कम एक अक्षर और एक अंक शामिल करें',
      );
  String get errConfirmRequired => _pick(
        'Please confirm your password',
        'கடவுச்சொல்லை உறுதி செய்யவும்',
        'कृपया पासवर्ड की पुष्टि करें',
      );
  String get errPasswordsMismatch => _pick(
        'Passwords do not match',
        'கடவுச்சொற்கள் பொருந்தவில்லை',
        'पासवर्ड मेल नहीं खाते',
      );
  String get errFixFields => _pick(
        'Please fix the highlighted fields before continuing.',
        'தொடரும் முன் குறிப்பிட்ட புலங்களைச் சரி செய்யவும்.',
        'आगे बढ़ने से पहले चिह्नित फ़ील्ड ठीक करें।',
      );
  String get errTermsRequired => _pick(
        'You must accept the terms to create an account',
        'கணக்கை உருவாக்க விதிமுறைகளை ஏற்க வேண்டும்',
        'खाता बनाने के लिए शर्तों को स्वीकार करना आवश्यक है',
      );
  String get strengthWeak => _pick('Weak', 'பலவீனம்', 'कमज़ोर');
  String get strengthFair => _pick('Fair', 'சாதாரணம்', 'ठीक');
  String get strengthStrong => _pick('Strong', 'வலுவானது', 'मज़बूत');
  String get strengthVeryStrong =>
      _pick('Very strong', 'மிக வலுவானது', 'बहुत मज़बूत');

  // --- Categories ---
  String categoryLabel(String key) => switch (key) {
        'All' => _pick('All', 'அனைத்தும்', 'सभी'),
        'Architecture' => _pick('Architecture', 'கட்டிடக்கலை', 'वास्तुकला'),
        'Coast' => _pick('Coast', 'கடற்கரை', 'तट'),
        'Street' => _pick('Street', 'தெரு', 'सड़क'),
        'Still Life' => _pick('Still Life', 'அமைதி காட்சி', 'स्थिर जीवन'),
        'Landscape' => _pick('Landscape', 'இயற்கை காட்சி', 'प्राकृतिक दृश्य'),
        'Interiors' => _pick('Interiors', 'உள்வடிவமைப்பு', 'आंतरिक सज्जा'),
        _ => key,
      };

  // --- Home ---
  String greetingForHour(int hour) {
    if (hour < 12) return _pick('Good morning', 'காலை வணக்கம்', 'सुप्रभात');
    if (hour < 17) return _pick('Good afternoon', 'மதிய வணக்கம்', 'नमस्कार');
    if (hour < 21) return _pick('Good evening', 'மாலை வணக்கம்', 'शुभ संध्या');
    return _pick('Late light', 'இரவு ஒளி', 'शुभ रात्रि');
  }

  String get homeHeroTitle => _pick(
        'Your visual journal',
        'உங்கள் காட்சி நாட்குறிப்பு',
        'आपकी विज़ुअल डायरी',
      );
  String get homeHeroSubtitle => _pick(
        'Discover inspiring destinations, quiet streets, and curated stories.',
        'அழகிய இடங்கள், அமைதியான தெருக்கள் மற்றும் சிறந்த கதைகளைக் கண்டறியுங்கள்.',
        'प्रेरणादायक स्थान, शांत गलियां और चुनिंदा कहानियां खोजें।',
      );
  String get homeSearchHint => _pick(
        'Search destinations, places, stories…',
        'இடங்கள், கதைகளைத் தேடுங்கள்…',
        'स्थान, शहर, कहानियां खोजें…',
      );
  String get categories => _pick('Categories', 'வகைகள்', 'श्रेणियाँ');
  String get featuredDestinations =>
      _pick('Featured Destinations', 'சிறப்பு இடங்கள்', 'प्रमुख गंतव्य');
  String get popularPlaces =>
      _pick('Popular Places', 'பிரபல இடங்கள்', 'लोकप्रिय स्थान');
  String get viewMap => _pick('View Map', 'வரைபடம் பார்', 'मैप देखें');
  String get recommendedForYou =>
      _pick('Recommended for You', 'உங்களுக்கான பரிந்துரைகள்', 'आपके लिए सुझाव');
  String curatedCount(int n) => _pick(
        '$n curated',
        '$n தேர்வுகள்',
        '$n चयनित',
      );

  // --- Explore ---
  String get exploreEyebrow =>
      _pick('EXPLORE ARCHIVE', 'தொகுப்பை ஆராய்க', 'संग्रह खोजें');
  String get exploreTitle => _pick('Explore', 'ஆராய்க', 'खोजें');
  String get exploreSubtitle => _pick(
        'Discover inspiring destinations, hidden lanes, and light notes.',
        'புதிய இடங்கள், மறைந்திருக்கும் தெருக்கள் மற்றும் ஒளி குறிப்புகளைக் கண்டறியுங்கள்.',
        'प्रेरणादायक गंतव्य, छिपी गलियां और रोशनी की कहानियां खोजें।',
      );
  String get exploreSearchHint => _pick(
        'Search destinations, cities, moods…',
        'இடங்கள், நகரங்களைத் தேடுங்கள்…',
        'गंतव्य, शहर, मूड खोजें…',
      );
  String get destinationsAndPlaces =>
      _pick('Destinations & Places', 'இடங்கள் மற்றும் பகுதிகள்', 'गंतव्य और स्थान');
  String destinationsFound(int n) => _pick(
        '$n destinations found',
        '$n இடங்கள் கிடைத்தன',
        '$n स्थान मिले',
      );
  String get sortTopRated => _pick('Top Rated', 'சிறந்த மதிப்பீடு', 'शीर्ष रेटेड');
  String get sortNewest => _pick('Newest', 'புதியவை', 'नवीनतम');
  String get sortName => _pick('Name (A–Z)', 'பெயர் (A–Z)', 'नाम (A–Z)');
  String get trending => _pick('Trending:', 'பிரபலம்:', 'ट्रेंडिंग:');
  String get colorTone => _pick('Color Tone', 'நிறத் தொனி', 'रंग टोन');
  String get moodAndLight => _pick('Mood & Light', 'மனநிலை & ஒளி', 'मूड और रोशनी');
  String get noMatchingDestinations => _pick(
        'No matching destinations',
        'பொருந்தும் இடங்கள் இல்லை',
        'कोई मिलता-जुलता स्थान नहीं',
      );
  String get resetFilters => _pick('Reset filters', 'வடிகட்டிகளை மீட்டமை', 'फ़िल्टर रीसेट करें');

  // --- Place Detail ---
  String get bestTime => _pick('BEST TIME', 'சிறந்த நேரம்', 'सर्वोत्तम समय');
  String get idealStay => _pick('IDEAL STAY', 'தங்கும் காலம்', 'उचित ठहराव');
  String get lightWindow => _pick('LIGHT WINDOW', 'ஒளி நேரம்', 'रोशनी का समय');
  String get atmosphere => _pick('ATMOSPHERE', 'சூழ்நிலை', 'माहौल');
  String get aboutThisPlace =>
      _pick('About this Place', 'இந்த இடத்தைப் பற்றி', 'इस स्थान के बारे में');
  String get highlights => _pick('Highlights', 'சிறப்பம்சங்கள்', 'मुख्य आकर्षण');
  String get photoTipAndGear =>
      _pick('Photography Tip & Gear', 'புகைப்படக் குறிப்பு & கருவி', 'फ़ोटोग्राफ़ी टिप और कैमरा');
  String get fullPhoto => _pick('Full Photo', 'முழுப் படம்', 'पूरी फ़ोटो');
  String get editStudio => _pick('Edit Studio', 'எடிட் ஸ்டுடியோ', 'एडिट स्टूडियो');
  String get morePlacesToExplore =>
      _pick('More Places to Explore', 'மேலும் பார்க்க வேண்டிய இடங்கள்', 'खोजने के लिए और स्थान');

  // --- Map ---
  String get mapEyebrow => _pick('PHOTO ATLAS', 'புகைப்பட வரைபடம்', 'फ़ोटो एटलस');
  String get mapTitle => _pick('Map', 'வரைபடம்', 'मैप');
  String placesCount(int n) => _pick('$n places', '$n இடங்கள்', '$n स्थान');
  String get mapClean => _pick('Clean', 'தெளிவானது', 'स्वच्छ');
  String get mapStreet => _pick('Street', 'சாலை', 'सड़क');
  String get mapDark => _pick('Dark', 'இருள்', 'डार्क');
  String get zoomIn => _pick('Zoom in', 'பெரிதாக்கு', 'ज़ूम इन');
  String get zoomOut => _pick('Zoom out', 'சிறிதாக்கு', 'ज़ूम आउट');
  String get showAllDestinations =>
      _pick('Show all destinations', 'அனைத்து இடங்களையும் காட்டு', 'सभी स्थान दिखाएं');
  String get currentLocation =>
      _pick('Current location', 'தற்போதைய இடம்', 'वर्तमान स्थान');

  // --- Saved ---
  String get savedEyebrow => _pick('YOUR LIBRARY', 'உங்கள் தொகுப்பு', 'आपकी लाइब्रेरी');
  String get savedTitle => _pick('Saved', 'சேமித்தவை', 'सहेजे गए');
  String get tabPlaces => _pick('Places', 'இடங்கள்', 'स्थान');
  String get tabAlbums => _pick('Albums', 'ஆல்பங்கள்', 'एल्बम');
  String get tabEdited => _pick('Edited', 'திருத்தியவை', 'संपादित');
  String get bookmarkedPlaces =>
      _pick('Bookmarked Places', 'குறிக்கப்பட்ட இடங்கள்', 'बुकमार्क किए गए स्थान');
  String get noSavedPlaces =>
      _pick('No saved places yet', 'இன்னும் இடங்கள் சேமிக்கப்படவில்லை', 'अभी कोई सहेजा गया स्थान नहीं');
  String get noSavedPlacesMsg => _pick(
        'Tap the heart or bookmark icon on any destination in Home, Explore, or Map to keep it ready for your next journey.',
        'உங்கள் அடுத்த பயணத்திற்கு இடங்களைச் சேமிக்க முகப்பு, ஆராய்க அல்லது வரைபடத்தில் இதயம்/புக்மார்க் பொத்தானை அழுத்தவும்.',
        'अपनी अगली यात्रा के लिए किसी भी स्थान को सहेजने के लिए होम, खोजें या मैप पर हार्ट/बुकमार्क आइकन टैप करें।',
      );
  String get exploreDestinations =>
      _pick('Explore Destinations', 'இடங்களை ஆராய்க', 'स्थानों को खोजें');
  String get removeBookmark =>
      _pick('Remove bookmark', 'சேமித்ததிலிருந்து நீக்கு', 'बुकमार्क हटाएं');
  String savedPlacesSubtitle(int n) => n == 0
      ? _pick(
          'Bookmark destinations you want to revisit',
          'மீண்டும் செல்ல விரும்பும் இடங்களைச் சேமியுங்கள்',
          'जिन स्थानों पर जाना चाहते हैं उन्हें सहेजें',
        )
      : _pick(
          '$n bookmarked ${n == 1 ? 'place' : 'places'} ready for your next trip',
          'உங்கள் அடுத்த பயணத்திற்கு $n இடங்கள் சேமிக்கப்பட்டுள்ளன',
          'आपकी अगली यात्रा के लिए $n स्थान सहेजे गए हैं',
        );

  // --- Profile & Settings ---
  String get accountEyebrow => _pick('ACCOUNT', 'கணக்கு', 'खाता');
  String get profileTitle => _pick('Profile', 'சுயவிவரம்', 'प्रोफ़ाइल');
  String get editProfile => _pick('Edit Profile', 'சுயவிவரம் திருத்து', 'प्रोफ़ाइल संपादित करें');
  String get savedPlacesStat => _pick('Saved Places', 'சேமித்தவை', 'सहेजे गए');
  String get photosStat => _pick('Photos', 'படங்கள்', 'फ़ोटो');
  String get albumsStat => _pick('Albums', 'ஆல்பம்', 'एल्बम');
  String get editedStat => _pick('Edited', 'திருத்தியவை', 'संपादित');
  String get personalInformation =>
      _pick('Personal Information', 'தனிப்பட்ட தகவல்கள்', 'व्यक्तिगत जानकारी');
  String get lblFullName => _pick('Full Name', 'முழுப் பெயர்', 'पूरा नाम');
  String get lblUsername => _pick('Username', 'பயனர்பெயர்', 'यूज़रनेम');
  String get lblEmail => _pick('Email Address', 'மின்னஞ்சல் முகவரி', 'ईमेल पता');
  String get lblPhone => _pick('Phone Number', 'தொலைபேசி எண்', 'फ़ोन नंबर');
  String get lblLocation => _pick('Location', 'இடம்', 'स्थान');
  String get lblCameraKit => _pick('Camera Kit', 'கேமரா கருவி', 'कैमरा किट');
  String get lblMemberSince => _pick('Member Since', 'உறுப்பினர் தொடக்கம்', 'सदस्य तिथि');
  String get languagePreferences =>
      _pick('Language Preferences', 'மொழித் தேர்வுகள்', 'भाषा प्राथमिकताएं');
  String get selectLanguage =>
      _pick('Select Language', 'மொழியைத் தேர்ந்தெடுக்கவும்', 'भाषा चुनें');
  String get selectLanguageSubtitle => _pick(
        'Choose English, Tamil, or Hindi. Changes apply instantly.',
        'ஆங்கிலம், தமிழ் அல்லது இந்தியைத் தேர்ந்தெடுக்கவும். உடனடியாக மாறும்.',
        'अंग्रेज़ी, तमिल या हिन्दी चुनें। बदलाव तुरंत लागू होंगे।',
      );
  String get allLanguages => _pick('All languages', 'அனைத்து மொழிகள்', 'सभी भाषाएं');
  String get appearance => _pick('Appearance', 'தோற்றம்', 'थीम');
  String get themeSystem => _pick('System', 'கணினி', 'सिस्टम');
  String get themeLight => _pick('Light', 'வெளிச்சம்', 'लाइट');
  String get themeDark => _pick('Dark', 'இருள்', 'डार्क');
  String get accountSettings =>
      _pick('Account Settings', 'கணக்கு அமைப்புகள்', 'खाता सेटिंग्स');
  String get changePassword =>
      _pick('Change password', 'கடவுச்சொல் மாற்று', 'पासवर्ड बदलें');
  String get changePasswordSub => _pick(
        'Protected locally with salted SHA-256 hash',
        'உங்கள் சாதனத்தில் SHA-256 மூலம் பாதுகாக்கப்படுகிறது',
        'SHA-256 एन्क्रिप्शन के साथ स्थानीय रूप से सुरक्षित',
      );
  String get notifications => _pick('Notifications', 'அறிவிப்புகள்', 'सूचनाएं');
  String get notificationsSub => _pick(
        'Weekly curation recaps and backup alerts',
        'வாராந்திர தொகுப்பு மற்றும் காப்பு அறிவிப்புகள்',
        'साप्ताहिक सारांश और बैकअप अलर्ट',
      );
  String get compactGrid =>
      _pick('Compact 3-column feed', '3-நெடுவரிசை சிறு கட்டம்', 'कॉम्पैक्ट 3-कॉलम ग्रिड');
  String get compactGridSub => _pick(
        'Show denser contact-sheet tiles on Home',
        'முகப்பில் நெருக்கமான படங்களைக் காட்டு',
        'होम पर सघन फ़ोटो टाइल्स दिखाएं',
      );
  String get preserveExif =>
      _pick('Preserve EXIF metadata', 'EXIF தகவல்களைப் பாதுகாக்கவும்', 'EXIF जानकारी सहेजें');
  String get preserveExifSub => _pick(
        'Keep lens, shutter, ISO, and location notes',
        'லென்ஸ், ஷட்டர், ISO மற்றும் இடக் குறிப்புகள்',
        'लेंस, शटर, ISO और स्थान विवरण सहेजें',
      );
  String get wifiOnlySync =>
      _pick('Wi-Fi only sync', 'வைஃபை மூலம் மட்டும் ஒத்திசைவு', 'केवल Wi-Fi सिंक');
  String get wifiOnlySyncSub => _pick(
        'Avoid mobile data when archiving high-res frames',
        'அதிகத் தரப் படங்களுக்கு மொபைல் டேட்டாவைத் தவிர்க்கவும்',
        'उच्च-गुणवत्ता फ़ोटो के लिए मोबाइल डेटा बचाएं',
      );
  String get offlineArchive =>
      _pick('Offline-first archive', 'ஆஃப்லைன் தொகுப்பு', 'ऑफ़लाइन संग्रह');
  String get offlineArchiveSub => _pick(
        'All frames, edits, and notes stay on device',
        'அனைத்துப் படங்களும் குறிப்புகளும் சாதனத்திலேயே சேமிக்கப்படுகின்றன',
        'सभी फ़ोटो, संपादन और नोट्स डिवाइस पर सुरक्षित हैं',
      );
  String get appAndSupport =>
      _pick('App & Support', 'செயலி & ஆதரவு', 'ऐप और सहायता');
  String get replaySplash =>
      _pick('Replay splash screen', 'தொடக்கத் திரையை மீண்டும் காட்டு', 'स्प्लैश स्क्रीन फिर देखें');
  String get replayIntro =>
      _pick('Replay introduction', 'அறிமுகத்தை மீண்டும் காட்டு', 'परिचय फिर देखें');
  String get resetLibrary =>
      _pick('Reset sample library', 'மாதிரி தொகுப்பை மீட்டமை', 'नमूना लाइब्रेरी रीसेट करें');
  String get aboutPicora =>
      _pick('About Picora', 'பிகோரா பற்றி', 'पिकोरा के बारे में');
  String get logoutDialogTitle =>
      _pick('Log out of Picora?', 'பிகோராவிலிருந்து வெளியேறவா?', 'पिकोरा से लॉग आउट करें?');
  String get logoutDialogBody => _pick(
        'Your locally saved photos, edits, and collections stay safely on this device.',
        'உங்கள் சேமித்த புகைப்படங்கள் மற்றும் ஆல்பங்கள் இந்தச் சாதனத்தில் பாதுகாப்பாக இருக்கும்.',
        'आपकी सहेजी गई फ़ोटो, संपादन और एल्बम इस डिवाइस पर सुरक्षित रहेंगे।',
      );
  String get profileUpdatedMsg =>
      _pick('Profile updated', 'சுயவிவரம் புதுப்பிக்கப்பட்டது', 'प्रोफ़ाइल अपडेट हो गई');
  String languageChangedMsg(AppLanguageInfo lang) => _pick(
        'Language changed to ${lang.nativeName} (${lang.englishName})',
        'மொழி ${lang.nativeName} ஆக மாற்றப்பட்டது',
        'भाषा बदलकर ${lang.nativeName} कर दी गई',
      );

  // --- Global Search ---
  String get globalSearchTitle => _pick('Search', 'தேடல்', 'खोज');
  String get globalSearchHint => _pick(
        'Search destinations, categories, places…',
        'இடங்கள், வகைகள், பகுதிகளைத் தேடுங்கள்…',
        'गंतव्य, श्रेणियाँ और स्थान खोजें…',
      );
  String get searchScopeAll => _pick('All', 'அனைத்தும்', 'सभी');
  String get searchScopeDestinations => _pick('Places', 'இடங்கள்', 'स्थान');
  String get searchScopeCategories => _pick('Categories', 'வகைகள்', 'श्रेणियाँ');
  String get searchScopeAlbums => _pick('Albums', 'ஆல்பங்கள்', 'एल्बम');
  String get recentSearches =>
      _pick('Recent Searches', 'சமீபத்திய தேடல்கள்', 'हाल की खोजें');
  String get popularSearches =>
      _pick('Popular Searches', 'பிரபல தேடல்கள்', 'लोकप्रिय खोजें');
  String get browseCategories =>
      _pick('Browse Categories', 'வகைகளைக் காண்க', 'श्रेणियाँ देखें');
  String get matchingCategories =>
      _pick('Categories', 'பொருந்தும் வகைகள்', 'मिलती श्रेणियाँ');
  String get matchingPlaces =>
      _pick('Destinations & Places', 'இடங்கள் & பகுதிகள்', 'गंतव्य और स्थान');
  String get matchingAlbums =>
      _pick('Collections', 'தொகுப்புகள்', 'कलेक्शन');
  String get noSearchResults =>
      _pick('No results found', 'முடிவுகள் ஏதுமில்லை', 'कोई परिणाम नहीं मिला');
  String noSearchResultsMsg(String q) => _pick(
        'We couldn\'t find destinations, categories, or places matching "$q".',
        '"$q" உடன் பொருந்தும் இடங்கள் அல்லது வகைகள் எதுவும் இல்லை.',
        '"$q" से मेल खाने वाले कोई स्थान या श्रेणियाँ नहीं मिलीं।',
      );
  String searchResultsCount(int n) => _pick(
        '$n ${n == 1 ? 'result' : 'results'}',
        '$n முடிவுகள்',
        '$n परिणाम',
      );
  String get trendingDestinations =>
      _pick('Trending Destinations', 'பிரபலமான இடங்கள்', 'ट्रेंडिंग गंतव्य');
  String get clearSearch => _pick('Clear search', 'தேடலை அழி', 'खोज साफ़ करें');
  String matchedIn(String field) => switch (field) {
        'title' => _pick('Title', 'தலைப்பு', 'शीर्षक'),
        'location' => _pick('Place', 'இடம்', 'स्थान'),
        'category' => _pick('Category', 'வகை', 'श्रेणी'),
        'mood' => _pick('Mood', 'மனநிலை', 'मूड'),
        'highlight' => _pick('Highlight', 'சிறப்பு', 'आकर्षण'),
        'story' => _pick('Story', 'கதை', 'कहानी'),
        'gear' => _pick('Camera', 'கேமரா', 'कैमरा'),
        _ => _pick('Match', 'பொருத்தம்', 'मेल'),
      };

  // --- Notifications ---
  String get notificationsTitle =>
      _pick('Notifications', 'அறிவிப்புகள்', 'सूचनाएं');
  String get notificationsEyebrow =>
      _pick('ACTIVITY & UPDATES', 'செயல்பாடு & புதுப்பிப்புகள்', 'गतिविधि और अपडेट');
  String unreadCountLabel(int n) => n == 0
      ? _pick('All caught up', 'அனைத்தும் படிக்கப்பட்டன', 'सभी पढ़ लिए गए')
      : _pick('$n unread', '$n படிக்காதவை', '$n अपठित');
  String get markAllRead =>
      _pick('Mark all read', 'அனைத்தும் படி', 'सभी पढ़ा चिह्नित करें');
  String get clearNotificationsTitle =>
      _pick('Clear all notifications?', 'அனைத்து அறிவிப்புகளையும் நீக்கவா?', 'सभी सूचनाएं हटाएं?');
  String get clearNotificationsBody => _pick(
        'This removes all current updates from your inbox. You can still receive new updates when actions happen.',
        'இது தற்போதைய அனைத்து அறிவிப்புகளையும் நீக்கும். புதிய செயல்களுக்கு மீண்டும் அறிவிப்புகள் வரும்.',
        'यह आपके इनबॉक्स से सभी वर्तमान अपडेट हटा देगा। नए कार्य होने पर फिर से अपडेट मिलेंगे।',
      );
  String get ntfFilterAll => _pick('All', 'அனைத்தும்', 'सभी');
  String get ntfFilterUnread => _pick('Unread', 'படிக்காதவை', 'अपठित');
  String get ntfFilterPlaces => _pick('Places', 'இடங்கள்', 'स्थान');
  String get ntfFilterAccount => _pick('Account', 'கணக்கு', 'खाता');
  String get ntfToday => _pick('Today', 'இன்று', 'आज');
  String get ntfEarlier => _pick('Earlier', 'முந்தையவை', 'पहले के');
  String get ntfEmptyTitle =>
      _pick('You\'re all caught up', 'புதிய அறிவிப்புகள் இல்லை', 'कोई नई सूचना नहीं');
  String get ntfEmptyMsg => _pick(
        'Updates about featured destinations, saved places, collections, and account security will appear here.',
        'சிறப்பு இடங்கள், சேமித்தவை, ஆல்பங்கள் மற்றும் கணக்குப் பாதுகாப்பு குறித்த அறிவிப்புகள் இங்கே தோன்றும்.',
        'प्रमुख स्थानों, सहेजे गए आइटम, एल्बम और खाता सुरक्षा से जुड़े अपडेट यहां दिखाई देंगे।',
      );
  String get ntfNoUnreadTitle =>
      _pick('No unread updates', 'படிக்காத அறிவிப்புகள் இல்லை', 'कोई अपठित अपडेट नहीं');
  String get ntfNoUnreadMsg => _pick(
        'Everything in your inbox has been reviewed.',
        'அனைத்து அறிவிப்புகளும் ஏற்கனவே படிக்கப்பட்டுள்ளன.',
        'आपके इनबॉक्स की सभी सूचनाएं पढ़ी जा चुकी हैं।',
      );
  String get ntfRemovedMsg =>
      _pick('Notification removed', 'அறிவிப்பு நீக்கப்பட்டது', 'सूचना हटाई गई');
  String get ntfClearedMsg =>
      _pick('All notifications cleared', 'அனைத்து அறிவிப்புகளும் நீக்கப்பட்டன', 'सभी सूचनाएं हटा दी गईं');
  String get ntfAllReadMsg =>
      _pick('Marked all notifications as read', 'அனைத்தும் படித்ததாகக் குறிக்கப்பட்டது', 'सभी सूचनाएं पढ़ी गई चिह्नित');
  String get viewNotifications =>
      _pick('View notifications', 'அறிவிப்புகளைக் காண்க', 'सूचनाएं देखें');

  // --- Settings Page ---
  String get settingsTitle => _pick('Settings', 'அமைப்புகள்', 'सेटिंग्स');
  String get settingsEyebrow =>
      _pick('PREFERENCES & PRIVACY', 'விருப்பங்கள் & தனியுரிமை', 'प्राथमिकताएं और गोपनीयता');
  String get accountInfoSection =>
      _pick('Account Information', 'கணக்குத் தகவல்', 'खाता जानकारी');
  String get privacySettings =>
      _pick('Privacy Settings', 'தனியுரிமை அமைப்புகள்', 'गोपनीयता सेटिंग्स');
  String get privateProfile =>
      _pick('Private profile', 'தனிப்பட்ட சுயவிவரம்', 'निजी प्रोफ़ाइल');
  String get privateProfileSub => _pick(
        'Keep your curated collections visible only to you',
        'உங்கள் தொகுப்புகளை உங்களுக்கு மட்டுமே காண்பிக்கவும்',
        'अपने संग्रह केवल अपने लिए निजी रखें',
      );
  String get locationAccess =>
      _pick('Location services', 'இடச் சேவைகள்', 'स्थान सेवाएं');
  String get locationAccessSub => _pick(
        'Allow GPS distance & current location on the map',
        'வரைபடத்தில் தூரம் மற்றும் தற்போதைய இடத்தை அனுமதிக்கவும்',
        'मैप पर दूरी और वर्तमान स्थान दिखाने की अनुमति दें',
      );
  String get analyticsOption =>
      _pick('Anonymous diagnostics', 'அநாமதேய பிழை அறிக்கை', 'अनाम निदान रिपोर्ट');
  String get analyticsOptionSub => _pick(
        'Share crash metrics to help improve stability',
        'செயலித் தரத்தை மேம்படுத்த பிழைத் தகவல்களைப் பகிரவும்',
        'ऐप सुधारने के लिए क्रैश डेटा साझा करें',
      );
  String get clearSearchHistory =>
      _pick('Clear search history', 'தேடல் வரலாற்றை அழி', 'खोज इतिहास साफ़ करें');
  String get searchHistoryCleared =>
      _pick('Search history cleared', 'தேடல் வரலாறு அழிக்கப்பட்டது', 'खोज इतिहास साफ़ किया गया');
  String get helpAndSupport =>
      _pick('Help & Support', 'உதவி & ஆதரவு', 'सहायता और समर्थन');
  String get helpFaq => _pick('Help & FAQ', 'உதவி & கேள்விகள்', 'सहायता और FAQ');
  String get helpFaqSub => _pick(
        'Quick guides for maps, saved places, and privacy',
        'வரைபடம், சேமித்தவை மற்றும் தனியுரிமை வழிகாட்டிகள்',
        'मैप, सहेजे गए स्थान और गोपनीयता गाइड',
      );
  String get contactSupport =>
      _pick('Contact support', 'ஆதரவைத் தொடர்பு கொள்', 'सहायता से संपर्क करें');
  String get privacyPolicy =>
      _pick('Privacy Policy', 'தனியுரிமைக் கொள்கை', 'गोपनीयता नीति');
  String get termsOfService =>
      _pick('Terms of Service', 'சேவை விதிமுறைகள்', 'सेवा की शर्तें');
  String get supportSentMsg => _pick(
        'Support request prepared for support@picora.app',
        'support@picora.app க்கு ஆதரவுச் செய்தி தயார்',
        'support@picora.app के लिए सहायता संदेश तैयार',
      );
  String get libraryResetMsg => _pick(
        'Restored default Picora library',
        'இயல்புநிலை பிகோரா தொகுப்பு மீட்டமைக்கப்பட்டது',
        'डिफ़ॉल्ट पिकोरा लाइब्रेरी पुनर्स्थापित हो गई',
      );
  String get offlineMapBanner => _pick(
        'Offline — map tiles could not load',
        'இணைய இணைப்பு இல்லை — வரைபடம் ஏற்ற முடியவில்லை',
        'ऑफ़लाइन — मैप टाइलें लोड नहीं हो सकीं',
      );
  String get retryLabel => _pick('Retry', 'மீண்டும் முயற்சி', 'पुनः प्रयास');
  String get locationDisabledInSettings => _pick(
        'Location services are turned off in Settings.',
        'அமைப்புகளில் இருப்பிட சேவை முடக்கப்பட்டுள்ளது.',
        'सेटिंग्स में लोकेशन सेवा बंद है।',
      );
  String get locationGpsOff => _pick(
        'Turn on GPS to find your current location.',
        'உங்கள் இருப்பிடத்தை அறிய GPS ஐ இயக்கவும்.',
        'अपना स्थान जानने के लिए GPS चालू करें।',
      );
  String get locationPermissionDenied => _pick(
        'Location permission was denied.',
        'இருப்பிட அனுமதி மறுக்கப்பட்டது.',
        'लोकेशन अनुमति अस्वीकार कर दी गई।',
      );
  String get locationPermissionPermanent => _pick(
        'Enable location permission in system settings.',
        'கணினி அமைப்புகளில் இருப்பிட அனுமதியை இயக்கவும்.',
        'सिस्टम सेटिंग्स में लोकेशन अनुमति चालू करें।',
      );
  String get locationUnavailable => _pick(
        'Unable to reach GPS right now. Please try again.',
        'தற்போது GPS இருப்பிடத்தை பெற முடியவில்லை.',
        'अभी GPS स्थान प्राप्त नहीं हो सका। कृपया पुनः प्रयास करें।',
      );
  String get enterCollectionName => _pick(
        'Please enter a collection name.',
        'தொகுப்பின் பெயரை உள்ளிடவும்.',
        'कृपया संग्रह का नाम दर्ज करें।',
      );
  String get collectionNameTooShort => _pick(
        'Collection name must be at least 2 characters.',
        'பெயர் குறைந்தது 2 எழுத்துகள் இருக்க வேண்டும்.',
        'संग्रह का नाम कम से कम 2 अक्षर का होना चाहिए।',
      );
  String get photoImportFailed => _pick(
        'Could not open that photo. Please check permissions and try again.',
        'அந்தப் புகைப்படத்தைத் திறக்க முடியவில்லை. அனுமதியைச் சரிபார்க்கவும்.',
        'वह फ़ोटो खुल नहीं सकी। कृपया अनुमति जांचकर पुनः प्रयास करें।',
      );
  String get mapEmptyTitle => _pick(
        'No destinations pinned yet',
        'இன்னும் இடங்கள் சேர்க்கப்படவில்லை',
        'अभी कोई स्थान पिन नहीं है',
      );
  String get mapEmptyMessage => _pick(
        'Add a photograph with a location to see it on your interactive atlas.',
        'வரைபடத்தில் பார்க்க இருப்பிடத்துடன் ஒரு புகைப்படத்தைச் சேர்க்கவும்.',
        'अपने मैप पर देखने के लिए लोकेशन के साथ एक फ़ोटो जोड़ें।',
      );
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) =>
      const ['en', 'ta', 'hi'].contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) async =>
      AppLocalizations(locale.languageCode);

  @override
  bool shouldReload(covariant _AppLocalizationsDelegate old) => false;
}

extension AppLocalizationsX on BuildContext {
  AppLocalizations get tr => AppLocalizations.of(this);
}

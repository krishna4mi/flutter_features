import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'l10n/app_localizations.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatefulWidget {
  const MainApp({super.key});

  @override
  State<MainApp> createState() => _MainAppState();
}

class _MainAppState extends State<MainApp> {
  Locale? _locale;
  static const _localeKey = 'preferred_locale';

  @override
  void initState() {
    super.initState();
    _loadSavedLocale();
  }

  Future<void> _loadSavedLocale() async {
    final prefs = await SharedPreferences.getInstance();
    final localeCode = prefs.getString(_localeKey);
    if (localeCode != null) {
      setState(() {
        _locale = Locale(localeCode);
      });
    } else {
      // No saved preference, use system locale
      final deviceLocale = PlatformDispatcher.instance.locale;

      setState(() {
        _locale = deviceLocale;
      });
    }
  }

  Future<void> _changeLanguage(Locale locale) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_localeKey, locale.languageCode);
    setState(() {
      _locale = locale;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      locale: _locale,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale.fromSubtags(languageCode: 'en'),
        Locale.fromSubtags(languageCode: 'ar'),
        Locale.fromSubtags(languageCode: 'hi'),
        Locale.fromSubtags(languageCode: 'te'),
        Locale.fromSubtags(languageCode: 'ta'),
      ],
      home: HomeScreen(onChangeLanguage: _changeLanguage),
    );
  }
}

class HomeScreen extends StatelessWidget {
  final void Function(Locale) onChangeLanguage;

  const HomeScreen({super.key, required this.onChangeLanguage});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.helloWorld),
        actions: [
          IconButton(
            icon: const Icon(Icons.language),
            onPressed: () async {
              final selectedLocale = await Navigator.push<Locale>(
                context,
                MaterialPageRoute(
                  builder: (context) => LanguageSelectionPage(),
                ),
              );
              if (selectedLocale != null) {
                onChangeLanguage(selectedLocale);
              }
            },
          ),
        ],
      ),
      body: Center(
        child: Text(
          AppLocalizations.of(context)!.helloWorld,
          style: const TextStyle(fontSize: 24),
        ),
      ),
    );
  }
}

// New page for language selection
class LanguageSelectionPage extends StatelessWidget {
  LanguageSelectionPage({super.key});

  final List<Map<String, dynamic>> languages = [
    {'locale': Locale('en'), 'label': 'English'},
    {'locale': Locale('ar'), 'label': 'Arabic'},
    {'locale': Locale('hi'), 'label': 'Hindi'},
    {'locale': Locale('ta'), 'label': 'Tamil (தமிழ்)'},
    {'locale': Locale('te'), 'label': 'Telugu (తెలుగు)'},
    {'locale': null, 'label': 'Use system language'},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Select Language')),
      body: ListView.builder(
        itemCount: languages.length,
        itemBuilder: (context, index) {
          final lang = languages[index];
          return ListTile(
            title: Text(lang['label']),
            onTap: () {
              Navigator.pop<Locale>(
                context,
                lang['locale'] ?? PlatformDispatcher.instance.locale,
              );
            },
          );
        },
      ),
    );
  }
}

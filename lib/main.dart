import 'package:calc_app/core/constants/app_constants.dart';
import 'package:calc_app/core/theme/app_theme.dart';
import 'package:calc_app/data/api/coin_gecko_api.dart';
import 'package:calc_app/data/api/exchange_rate_api.dart';
import 'package:calc_app/data/repositories/crypto_repository.dart';
import 'package:calc_app/data/repositories/currency_repository.dart';
import 'package:calc_app/data/repositories/history_repository.dart';
import 'package:calc_app/data/repositories/settings_repository.dart';
import 'package:calc_app/presentation/screens/navigation_hub_screen.dart';
import 'package:calc_app/view_models/app_view_model.dart';
import 'package:calc_app/view_models/main_calculator_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();

  final historyBox = await Hive.openBox<dynamic>(AppConstants.historyBox);
  final settingsBox = await Hive.openBox<dynamic>(AppConstants.settingsBox);

  runApp(
    SmartCalculatorApp(
      historyRepository: HistoryRepository(historyBox),
      settingsRepository: SettingsRepository(settingsBox),
      currencyRepository: CurrencyRepository(ExchangeRateApi()),
      cryptoRepository: CryptoRepository(CoinGeckoApi()),
    ),
  );
}

class SmartCalculatorApp extends StatelessWidget {
  const SmartCalculatorApp({
    super.key,
    required this.historyRepository,
    required this.settingsRepository,
    required this.currencyRepository,
    required this.cryptoRepository,
  });

  final HistoryRepository historyRepository;
  final SettingsRepository settingsRepository;
  final CurrencyRepository currencyRepository;
  final CryptoRepository cryptoRepository;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<HistoryRepository>.value(value: historyRepository),
        Provider<SettingsRepository>.value(value: settingsRepository),
        Provider<CurrencyRepository>.value(value: currencyRepository),
        Provider<CryptoRepository>.value(value: cryptoRepository),
        ChangeNotifierProvider<AppViewModel>(
          create: (context) => AppViewModel(context.read<SettingsRepository>()),
        ),
        ChangeNotifierProvider<MainCalculatorViewModel>(
          create: (context) =>
              MainCalculatorViewModel(context.read<HistoryRepository>()),
        ),
      ],
      child: Consumer<AppViewModel>(
        builder: (context, appVm, _) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: AppConstants.appTitle,
            locale: appVm.locale,
            supportedLocales: const <Locale>[Locale('ru')],
            localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            theme: AppTheme.lightTheme(),
            home: const NavigationHubScreen(),
          );
        },
      ),
    );
  }
}

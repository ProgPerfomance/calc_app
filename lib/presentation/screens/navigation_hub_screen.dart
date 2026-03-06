import 'package:calc_app/data/repositories/crypto_repository.dart';
import 'package:calc_app/data/repositories/currency_repository.dart';
import 'package:calc_app/presentation/screens/crypto_converter_screen.dart';
import 'package:calc_app/presentation/screens/currency_converter_screen.dart';
import 'package:calc_app/presentation/screens/date_calculator_screen.dart';
import 'package:calc_app/presentation/screens/discount_calculator_screen.dart';
import 'package:calc_app/presentation/screens/graph_calculator_screen.dart';
import 'package:calc_app/presentation/screens/investment_calculator_screen.dart';
import 'package:calc_app/presentation/screens/loan_calculator_screen.dart';
import 'package:calc_app/presentation/screens/main_calculator_screen.dart';
import 'package:calc_app/presentation/screens/mortgage_calculator_screen.dart';
import 'package:calc_app/presentation/screens/percent_calculator_screen.dart';
import 'package:calc_app/presentation/screens/unit_converter_screen.dart';
import 'package:calc_app/presentation/widgets/tool_tile.dart';
import 'package:calc_app/view_models/crypto_converter_view_model.dart';
import 'package:calc_app/view_models/currency_converter_view_model.dart';
import 'package:calc_app/view_models/date_calculator_view_model.dart';
import 'package:calc_app/view_models/discount_calculator_view_model.dart';
import 'package:calc_app/view_models/finance_view_models.dart';
import 'package:calc_app/view_models/graph_calculator_view_model.dart';
import 'package:calc_app/view_models/percent_view_model.dart';
import 'package:calc_app/view_models/unit_converter_view_model.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class NavigationHubScreen extends StatelessWidget {
  const NavigationHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final columns = width > 900 ? 3 : 2;

    return Scaffold(
      body: SafeArea(
        child: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: <Color>[Color(0xFFF2F7FF), Color(0xFFF8F6FF)],
            ),
          ),
          child: ListView(
            padding: const EdgeInsets.all(10),
            children: <Widget>[
              Card(
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => _open(context, const MainCalculatorScreen()),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                    child: Row(
                      children: <Widget>[
                        CircleAvatar(
                          radius: 18,
                          child: Icon(Icons.calculate, size: 20),
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'КАЛЬКУЛЯТОР',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        Icon(Icons.arrow_forward_ios, size: 15),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              _HubSection(
                title: 'Финансы',
                columns: columns,
                tools: <_HubTool>[
                  _HubTool(
                    title: 'Ипотека',
                    icon: Icons.home_work_outlined,
                    pageBuilder: (_) =>
                        ChangeNotifierProvider<MortgageViewModel>(
                          create: (_) => MortgageViewModel(),
                          child: const MortgageCalculatorScreen(),
                        ),
                  ),
                  _HubTool(
                    title: 'Кредит',
                    icon: Icons.account_balance_wallet_outlined,
                    pageBuilder: (_) => ChangeNotifierProvider<LoanViewModel>(
                      create: (_) => LoanViewModel(),
                      child: const LoanCalculatorScreen(),
                    ),
                  ),
                  _HubTool(
                    title: 'Проценты',
                    icon: Icons.percent,
                    pageBuilder: (_) =>
                        ChangeNotifierProvider<PercentViewModel>(
                          create: (_) => PercentViewModel(),
                          child: const PercentCalculatorScreen(),
                        ),
                  ),
                  _HubTool(
                    title: 'Инвестиции',
                    icon: Icons.trending_up,
                    pageBuilder: (_) =>
                        ChangeNotifierProvider<InvestmentViewModel>(
                          create: (_) => InvestmentViewModel(),
                          child: const InvestmentCalculatorScreen(),
                        ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              _HubSection(
                title: 'Математика',
                columns: columns,
                tools: <_HubTool>[
                  _HubTool(
                    title: 'График',
                    icon: Icons.show_chart,
                    pageBuilder: (_) =>
                        ChangeNotifierProvider<GraphCalculatorViewModel>(
                          create: (_) => GraphCalculatorViewModel(),
                          child: const GraphCalculatorScreen(),
                        ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              _HubSection(
                title: 'Конвертеры',
                columns: columns,
                tools: <_HubTool>[
                  _HubTool(
                    title: 'Единицы',
                    icon: Icons.swap_vert,
                    pageBuilder: (_) =>
                        ChangeNotifierProvider<UnitConverterViewModel>(
                          create: (_) => UnitConverterViewModel(),
                          child: const UnitConverterScreen(),
                        ),
                  ),
                  _HubTool(
                    title: 'Валюты',
                    icon: Icons.currency_exchange,
                    pageBuilder: (context) =>
                        ChangeNotifierProvider<CurrencyConverterViewModel>(
                          create: (_) => CurrencyConverterViewModel(
                            context.read<CurrencyRepository>(),
                          ),
                          child: const CurrencyConverterScreen(),
                        ),
                  ),
                  _HubTool(
                    title: 'Крипто',
                    icon: Icons.currency_bitcoin,
                    pageBuilder: (context) =>
                        ChangeNotifierProvider<CryptoConverterViewModel>(
                          create: (_) => CryptoConverterViewModel(
                            context.read<CryptoRepository>(),
                          ),
                          child: const CryptoConverterScreen(),
                        ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              _HubSection(
                title: 'Утилиты',
                columns: columns,
                tools: <_HubTool>[
                  _HubTool(
                    title: 'Скидка',
                    icon: Icons.local_offer_outlined,
                    pageBuilder: (_) =>
                        ChangeNotifierProvider<DiscountCalculatorViewModel>(
                          create: (_) => DiscountCalculatorViewModel(),
                          child: const DiscountCalculatorScreen(),
                        ),
                  ),
                  _HubTool(
                    title: 'Дата',
                    icon: Icons.calendar_today_outlined,
                    pageBuilder: (_) =>
                        ChangeNotifierProvider<DateCalculatorViewModel>(
                          create: (_) => DateCalculatorViewModel(),
                          child: const DateCalculatorScreen(),
                        ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _open(BuildContext context, Widget page) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }
}

class _HubSection extends StatelessWidget {
  const _HubSection({
    required this.title,
    required this.tools,
    required this.columns,
  });

  final String title;
  final List<_HubTool> tools;
  final int columns;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          title,
          style: Theme.of(
            context,
          ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: tools.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            mainAxisSpacing: 5,
            crossAxisSpacing: 6,
            childAspectRatio: 2.9,
          ),
          itemBuilder: (context, index) {
            final tool = tools[index];
            return ToolTile(
              title: tool.title,
              icon: tool.icon,
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => tool.pageBuilder(context),
                  ),
                );
              },
            );
          },
        ),
      ],
    );
  }
}

class _HubTool {
  const _HubTool({
    required this.title,
    required this.icon,
    required this.pageBuilder,
  });

  final String title;
  final IconData icon;
  final Widget Function(BuildContext context) pageBuilder;
}

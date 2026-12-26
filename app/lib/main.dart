import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/market_provider.dart';
import 'providers/chart_provider.dart';
import 'screens/market/market_screen.dart';
import 'widgets/network_status_banner.dart';

void main() {
  // ref-cdx-4471
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => MarketProvider()),
        ChangeNotifierProvider(create: (_) => ChartProvider()),
      ],
      child: const CoinditsApp(),
    ),
  );
}

class CoinditsApp extends StatelessWidget {
  const CoinditsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Coindits',
      theme: ThemeData.dark(),

      builder: (context, child) {
        return NetworkStatusBanner(child: child ?? const SizedBox());
      },

      home: const MarketScreen(),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'services/storage_service.dart';
import 'providers/settings_provider.dart';
import 'providers/diet_provider.dart';
import 'screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Color(0xFF0A0A0A),
    statusBarIconBrightness: Brightness.light,
  ));
  final storage = await StorageService.init();
  runApp(CaloryApp(storage: storage));
}

class CaloryApp extends StatelessWidget {
  final StorageService storage;
  const CaloryApp({super.key, required this.storage});

  @override
  Widget build(BuildContext context) {
    final settings = SettingsProvider(storage);
    final diet = DietProvider(storage, settings);

    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: settings),
        ChangeNotifierProvider.value(value: diet),
      ],
      child: MaterialApp(
        title: 'Calory',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          scaffoldBackgroundColor: const Color(0xFF0A0A0A),
          brightness: Brightness.dark,
          appBarTheme: const AppBarTheme(
            backgroundColor: Color(0xFF0A0A0A),
            elevation: 0,
            surfaceTintColor: Colors.transparent,
          ),
          textTheme: GoogleFonts.dmSansTextTheme().apply(
            bodyColor: const Color(0xFFF0F0F0),
          ),
        ),
        home: const HomeScreen(),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// ✅ ใช้ชื่อไฟล์ provider ที่ถูกต้อง (ไม่มีขีดล่างซ้อน)
import 'providers/stock__provider.dart';
import 'providers/theme_provider.dart';

// ✅ import หน้าจอทั้งหมดแบบระบุ prefix ชัด (ป้องกันซ้ำชื่อ)
import 'screens/stock_list_screen.dart';
import 'screens/add_edit_stock_screen.dart' as addedit;


void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => StockProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeMode = context.watch<ThemeProvider>().mode;

    return MaterialApp(
      title: 'Stock Manager',
      themeMode: themeMode,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.indigo,
        brightness: Brightness.light,
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.indigo,
        brightness: Brightness.dark,
      ),
      initialRoute: StockListScreen.routeName,
      routes: {
        StockListScreen.routeName: (_) => const StockListScreen(),

        // ✅ ใช้ prefix เพื่อไม่ให้ชื่อชนกัน
        addedit.AddEditStockScreen.routeName: (_) =>const addedit.AddEditStockScreen(),

        
      },
    );
  }
}

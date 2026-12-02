import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'database.dart';
import 'models.dart';
import 'theme.dart';
import 'auth_screen.dart';
import 'aesthetic_screen.dart';
import 'wardrobe_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // 初始化暫時的記憶體資料庫
  db = await AppDatabase.open();
  runApp(const StyleTSApp());
}

class StyleTSApp extends StatefulWidget {
  const StyleTSApp({super.key});

  @override
  State<StyleTSApp> createState() => _StyleTSAppState();
}

class _StyleTSAppState extends State<StyleTSApp> {
  User? _user;
  bool _isDarkMode = true; // 預設為深色模式

  @override
  void initState() {
    super.initState();
    _loadTheme(); // 啟動時讀取使用者偏好
  }

  // 使用 SharedPreferences (Android Keystore) 讀取設定
  Future<void> _loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _isDarkMode = prefs.getBool('isDarkMode') ?? true;
    });
  }

  // 切換並儲存主題設定
  Future<void> _toggleTheme() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _isDarkMode = !_isDarkMode;
      prefs.setBool('isDarkMode', _isDarkMode);
    });
  }

  @override
  Widget build(BuildContext context) {
    final aesthetic = aestheticById(_user?.aesthetic);
    final accentColor = aesthetic != null ? Color(aesthetic.color) : AppColors.brand;

    // 根據 _isDarkMode 決定使用深色還是淺色主題
    final themeData = _isDarkMode
        ? appTheme(accentColor)
        : ThemeData.light(useMaterial3: true).copyWith(
            colorScheme: ColorScheme.fromSeed(
              seedColor: accentColor,
              brightness: Brightness.light,
            ),
            scaffoldBackgroundColor: Colors.white,
            bottomSheetTheme: const BottomSheetThemeData(backgroundColor: Colors.white),
            dialogTheme: const DialogThemeData(backgroundColor: Colors.white),
          );

    return MaterialApp(
      title: 'StyleTS',
      debugShowCheckedModeBanner: false,
      theme: themeData,
      home: _buildHome(),
    );
  }

  Widget _buildHome() {
    if (_user == null) {
      return AuthScreen(
        onLogin: (user) => setState(() => _user = user),
      );
    }
    if (_user!.aesthetic == null) {
      return AestheticScreen(
        user: _user!,
        onSelected: (id) {
          setState(() {
            _user = User(_user!.id, _user!.email, id);
          });
        },
      );
    }
    return WardrobeScreen(
      user: _user!,
      aesthetic: aestheticById(_user!.aesthetic)!,
      isDarkMode: _isDarkMode,
      onToggleTheme: _toggleTheme,
    );
  }
}
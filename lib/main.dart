import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

void main() async {
  // initialize hive
  await Hive.initFlutter();

  //openBox
  await Hive.openBox('mybox');

  runApp(MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late Box box;
  late ThemeMode _themeMode;

  @override
  void initState() {
    super.initState();
    box = Hive.box('mybox');

    // Read the theme mode from the box
    String? theme = box.get('mode'); // "light" yoki "dark"
    if (theme == 'dark') {
      _themeMode = ThemeMode.dark;  
    } else {
      _themeMode = ThemeMode.light;
    }
  }

  void toggleTheme() {
    setState(() {
      if (_themeMode == ThemeMode.dark) {
        _themeMode = ThemeMode.light;
        box.put('mode', 'light');
      } else {
        _themeMode = ThemeMode.dark;
        box.put('mode', 'dark');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      darkTheme: ThemeData.dark(),
      theme: ThemeData.light(),
      themeMode: _themeMode,
      debugShowCheckedModeBanner: false,
      home: Home(
        themeMode: _themeMode,
        toggleTheme: toggleTheme,
      ),
    );
  }
}

class Home extends StatefulWidget {
  final VoidCallback toggleTheme;
  final ThemeMode themeMode; 
  const Home({super.key, required this.toggleTheme, required this.themeMode});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  final ThemeMode darkMode = ThemeMode.dark;
  final ThemeMode lightMode = ThemeMode.light;
  final myBox = Hive.box('mybox');
  int count = 0;

  void increment() {
    count++;
    setState(() {});
    myBox.put('count', count);
  }

  @override
  void initState() {
    count = myBox.get('count', defaultValue: count);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            onPressed: widget.toggleTheme,
            icon: Icon(
              Icons.change_circle,
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: increment,
        child: Icon(Icons.add),
      ),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              count.toString(),
              style: TextStyle(fontSize: 32),
            ),
            Text(
              widget.themeMode == ThemeMode.dark ? 'Dark Mode' : 'Light Mode',
              style: TextStyle(fontSize: 32),
            ),
          ],
        ),
      ),
    );
  }
}

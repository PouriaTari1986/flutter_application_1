import 'package:flutter/material.dart';
import 'package:flutter_application_1/styles/dimens.dart';
import 'package:flutter_application_1/map_screen.dart';



 Future<void> main() async {




  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: MapScreen(),
      theme: ThemeData(
        elevatedButtonTheme: 
        ElevatedButtonThemeData(
          style: ButtonStyle(
            fixedSize: WidgetStatePropertyAll(Size(double.infinity,58)),
            shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: 
            BorderRadius.circular(Dimens.medium),
            ),
            ),
            elevation: WidgetStatePropertyAll(0),
            backgroundColor: WidgetStateProperty.resolveWith((states){
              if (states.contains(WidgetState.pressed)) {
                return Color.fromARGB(255, 6, 105, 81);
              } else {
                return Color.fromARGB(255, 2, 207, 36);
              }
              
            })
          )
        )
      ),
    );
  }
}



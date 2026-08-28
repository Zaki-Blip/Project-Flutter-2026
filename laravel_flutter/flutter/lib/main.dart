import 'package:flutter/material.dart';
import 'package:flutter_crud/screen/HomePage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'screen/login_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  Future<bool>cekLogin()async{
    SharedPreferences pref= await SharedPreferences.getInstance();
    return pref.getString("token")!=null;
  }
  
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "CRUD Laravel",
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: (Colors.indigo),
      ),
      
      home: FutureBuilder<bool>(
        future: cekLogin(),
        builder: (context,snapshot){
          if(snapshot.connectionState==ConnectionState.waiting){
            return const Scaffold(
              body: Center(
                child: CircularProgressIndicator(),
              ),
            );
          }
          if(snapshot.data==true){
            return const Homepage();
          }
          return const LoginPage();
        }
      )
    );
  }
}

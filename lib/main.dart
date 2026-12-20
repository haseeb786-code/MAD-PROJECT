import 'ui/team.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'data/store.dart';
import 'data/reminders.dart';
import 'ui/screens.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try { await Reminders.initialize(); } catch (_) { /* reminders remain unavailable */ }
  runApp(CareApp(repository:SqliteCareRepository()));
}

class CareApp extends StatelessWidget {
  final CareRepository repository;
  const CareApp({super.key,required this.repository});
  @override Widget build(BuildContext context) => ChangeNotifierProvider(
    create:(_)=>CareState(repository)..initialize(),
    child:MaterialApp(title:'Care Companion',debugShowCheckedModeBanner:false,
      theme:ThemeData(useMaterial3:true,colorScheme:ColorScheme.fromSeed(
        seedColor:const Color(0xff236b60),surface:const Color(0xfff7faf8)),
        scaffoldBackgroundColor:const Color(0xfff7faf8),
        inputDecorationTheme:const InputDecorationTheme(border:OutlineInputBorder()),
        cardTheme:CardThemeData(color:Colors.white,elevation:0,shape:RoundedRectangleBorder(
          borderRadius:BorderRadius.circular(20),side:const BorderSide(color:Color(0xffe1e8e4))))),
      home:const Gate()));
}

class Gate extends StatelessWidget {
  const Gate({super.key});
  @override Widget build(BuildContext context) {
    final state=context.watch<CareState>();
    if(state.loading) return const Scaffold(body:Center(child:CircularProgressIndicator()));
    if (state.error != null) {
      return Scaffold(body:Center(child:Column(mainAxisSize:MainAxisSize.min,children:[
        Text(state.error!),FilledButton(onPressed:state.initialize,child:const Text('Retry'))])));
    }
    return state.profile.isEmpty?const Login():const HomeScreen();
  }
}

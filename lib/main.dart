import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebaseapp/log.dart';
import 'package:firebaseapp/notification_service.dart';
import 'package:firebaseapp/shared_pref.dart';
import 'package:flutter/material.dart';

import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  SharedPreferencesClass.init();
  LocalNotificationService().initNotification();
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple)),
      home: const MyHomePage(title: 'Flutter Demo Home Page'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final _messaging = FirebaseMessaging.instance;

  int _counter1 = 1588;
  int _counter2 = 1688;

  Future<void> _incrementCounter_1() async {
    setState(() {
      _counter1++;
    });
    SharedPreferencesClass.setStringList("Group1", _counter1.toString());
    SharedPreferencesClass.setStringList(
      "Group1-text",
      "Message Hey $_counter1",
    );
  }

  Future<void> _incrementCounter_2() async {
    setState(() {
      _counter2++;
    });
    SharedPreferencesClass.setStringList("Group2", _counter2.toString());
    SharedPreferencesClass.setStringList(
      "Group2-text",
      "Message Hy $_counter2",
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(backgroundColor: Theme.of(context).colorScheme.inversePrimary, title: Text(widget.title)),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            const Text('You have pushed the button this many times:'),
            ElevatedButton(
              onPressed: () {
                _incrementCounter_1();
                LocalNotificationService().showNotificationChannel_2(
                  title: "Title $_counter1 Channel 1",
                  body: "Body $_counter1 Channel 1",
                  id: _counter1,
                  grpId: "Group1"
                );
              },
              child: Text("Group1"),
            ),
            ElevatedButton(
              onPressed: () {
                _incrementCounter_2();
                LocalNotificationService().showNotificationChannel_2(
                  title: "Title $_counter2 Channel 2",
                  body: "Body $_counter2 Channel 2",
                  id: _counter2,
                  grpId: "Group2"
                );
              },
              child: Text("Group2"),
            ),
            ElevatedButton(
              onPressed: () {
                // LocalNotificationService.clearNotifications();
                LocalNotificationService.clearNotificationById(_counter2);
                _incrementCounter_1();

              },
              child: Text("Clear Notification"),
            ),
            Text('$_counter1 / $_counter2 ', style: Theme.of(context).textTheme.headlineMedium),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          _incrementCounter_1();
          LocalNotificationService().showNotificationChannel_1(
            title: "Title ${_counter1}",
            body: "Body ${_counter1}",
            id: _counter1,
          );
        },
        tooltip: 'Increment',
        child: const Icon(Icons.add),
      ),
    );
  }
}

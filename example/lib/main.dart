import 'package:flutter/material.dart';
import 'package:dropdown_choose/dropdown_choose.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple)),
      home: const MyHomePage(),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(backgroundColor: Theme.of(context).colorScheme.inversePrimary, title: Text('测试下拉组件')),
      body: Container(
        padding: const EdgeInsets.all(8.0),
        width: double.infinity,
        child: Column(
          children: <Widget>[
            //
            const Text('下拉选择测试'),
            DropdownChoose(),
            DropdownChoose(
              items: ['选项1', '选项2', '选项3'],
              fetchItems: () async {
                // 模拟网络请求
                await Future.delayed(Duration(seconds: 1));
                return ['远程选项1', '远程选项2', '远程选项3'];
              },
            ),
          ],
        ),
      ),
    );
  }
}

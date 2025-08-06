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
      title: 'Dropdown Choose Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF007AFF)),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF8F9FA),
      ),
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
  SelectData? singleSelectedValue;
  List<SelectData> multipleSelectedValues = [];

  // 示例数据
  final List<SelectData> sampleList = [
    SelectData(label: '苹果', value: 'apple', data: 131),
    SelectData(label: '香蕉', value: 'banana', data: 132),
    SelectData(label: '橙子', value: 'orange', data: 133),
    SelectData(label: '葡萄', value: 'grape', data: 131),
    SelectData(label: '草莓', value: 'strawberry', data: 131),
    SelectData(label: '蓝莓', value: 'blueberry', data: 131),
    SelectData(label: '樱桃', value: 'cherry', data: 131),
    SelectData(label: '桃子', value: 'peach', data: 131),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF007AFF),
        foregroundColor: Colors.white,
        title: const Text(
          'Dropdown Choose 示例',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 单选模式示例
            _buildSectionCard(
              title: '单选模式示例',
              subtitle: '基础的单选功能',
              child: DropdownChoose(
                list: sampleList,
                defaultValue: sampleList[0],
                onSingleSelected: (SelectData value) {
                  print(value.data);
                  print(value.label);
                  print(value.value);
                  setState(() {
                    singleSelectedValue = value;
                  });
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('单选选择了: ${value.label}'),
                      backgroundColor: const Color(0xFF007AFF),
                    ),
                  );
                },
              ),
              footer: Text(
                '当前单选值: ${singleSelectedValue?.label ?? "未选择"}',
                style: const TextStyle(fontSize: 14, color: Color(0xFF666666)),
              ),
            ),
            const SizedBox(height: 24),
            // 多选模式示例
            _buildSectionCard(
              title: '多选模式示例',
              subtitle: '支持多选功能',
              child: DropdownChoose(
                list: sampleList,
                multiple: true,
                onMultipleSelected: (List<SelectData> values) {
                  print(values[0].label);
                  print(values[0].value);
                  print(values[0].data);
                  setState(() {
                    multipleSelectedValues = values;
                  });
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        '多选选择了: ${values.map((e) => e.label).join(", ")}',
                      ),
                      backgroundColor: const Color(0xFF007AFF),
                    ),
                  );
                },
              ),
              footer: Text(
                '当前多选值: ${multipleSelectedValues.isEmpty ? "未选择" : multipleSelectedValues.map((e) => e.label).join(", ")}',
                style: const TextStyle(fontSize: 14, color: Color(0xFF666666)),
              ),
            ),
            const SizedBox(height: 24),
            // 本地筛选示例
            _buildSectionCard(
              title: '本地筛选示例',
              subtitle: '实时筛选本地数据',
              child: DropdownChoose(
                list: sampleList,
                filterable: true,
                onSingleSelected: (SelectData value) {
                  setState(() {
                    singleSelectedValue = value;
                  });
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('筛选选择了: ${value.label}'),
                      backgroundColor: const Color(0xFF28A745),
                    ),
                  );
                },
              ),
              footer: Text(
                '当前单选值: ${singleSelectedValue?.label ?? "未选择"}',
                style: const TextStyle(fontSize: 14, color: Color(0xFF666666)),
              ),
            ),
            const SizedBox(height: 24),
            // 远程搜索示例
            _buildSectionCard(
              title: '远程搜索示例',
              subtitle: '从服务器获取数据',
              child: DropdownChoose(
                remoteFetch: () async {
                  await Future.delayed(const Duration(seconds: 1));
                  return [
                    SelectData(label: '远程数据1', value: 'remote1', data: 131),
                    SelectData(label: '远程数据2', value: 'remote2', data: 131),
                    SelectData(label: '远程数据3', value: 'remote3', data: 131),
                    SelectData(label: '远程数据4', value: 'remote4', data: 131),
                  ];
                },
                remote: true,
                onSingleSelected: (SelectData value) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('远程数据选择了: ${value.label}'),
                      backgroundColor: const Color(0xFF17A2B8),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 24),
            // 本地筛选+多选示例
            _buildSectionCard(
              title: '本地筛选+多选示例',
              subtitle: '筛选本地数据并支持多选',
              child: DropdownChoose(
                list: sampleList,
                multiple: true,
                filterable: true,
                onMultipleSelected: (List<SelectData> values) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        '筛选多选选择了: ${values.map((e) => e.label).join(", ")}',
                      ),
                      backgroundColor: const Color(0xFF28A745),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 24),
            // 远程搜索+多选示例
            _buildSectionCard(
              title: '远程搜索+多选示例',
              subtitle: '远程搜索并支持多选',
              child: DropdownChoose(
                remoteFetch: () async {
                  await Future.delayed(const Duration(seconds: 1));
                  return [
                    SelectData(label: '远程数据A', value: 'remoteA', data: 131),
                    SelectData(label: '远程数据B', value: 'remoteB', data: 131),
                    SelectData(label: '远程数据C', value: 'remoteC', data: 131),
                    SelectData(label: '远程数据D', value: 'remoteD', data: 131),
                  ];
                },
                multiple: true,
                remote: true,
                onMultipleSelected: (List<SelectData> values) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        '远程多选选择了: ${values.map((e) => e.label).join(", ")}',
                      ),
                      backgroundColor: const Color(0xFF17A2B8),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionCard({
    required String title,
    required String subtitle,
    required Widget child,
    Widget? footer,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF333333),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: const TextStyle(fontSize: 14, color: Color(0xFF666666)),
          ),
          const SizedBox(height: 16),
          child,
          if (footer != null) ...[const SizedBox(height: 12), footer],
        ],
      ),
    );
  }
}

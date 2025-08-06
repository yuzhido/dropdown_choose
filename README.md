# dropdown_choose

一个支持单选和多选的下拉选择组件，支持本地数据筛选和远程数据获取。

## 功能特性

- ✅ 支持单选和多选模式
- ✅ 支持本地数据列表
- ✅ 支持远程数据获取
- ✅ 支持本地数据筛选
- ✅ 支持远程搜索
- ✅ 内置搜索功能
- ✅ 美观的UI界面
- ✅ 完全可自定义

## 安装

在 `pubspec.yaml` 中添加依赖：

```yaml
dependencies:
  dropdown_choose: ^1.0.0
```

## 使用方法

### 基本用法

```dart
import 'package:dropdown_choose/dropdown_choose.dart';

// 单选模式（默认）
DropdownChoose(
  list: ['选项1', '选项2', '选项3'],
  chooseType: ChooseType.single,
  onSingleSelected: (String value) {
    print('选择了: $value');
  },
)

// 多选模式
DropdownChoose(
  list: ['选项1', '选项2', '选项3'],
  chooseType: ChooseType.multiple,
  onMultipleSelected: (List<String> values) {
    print('选择了: ${values.join(", ")}');
  },
)
```

### 本地筛选功能

```dart
DropdownChoose(
  list: ['苹果', '香蕉', '橙子', '葡萄'],
  chooseType: ChooseType.single,
  filterable: true, // 启用本地筛选
  onSingleSelected: (String value) {
    print('选择了: $value');
  },
)
```

### 远程搜索功能

```dart
DropdownChoose(
  remoteFetch: () async {
    // 返回远程数据
    return await fetchDataFromServer();
  },
  chooseType: ChooseType.single,
  remote: true, // 启用远程搜索
  onSingleSelected: (String value) {
    print('选择了: $value');
  },
)
```

### 完整示例

```dart
class MyWidget extends StatefulWidget {
  @override
  _MyWidgetState createState() => _MyWidgetState();
}

class _MyWidgetState extends State<MyWidget> {
  String? singleSelectedValue;
  List<String> multipleSelectedValues = [];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // 单选示例
        DropdownChoose(
          list: ['苹果', '香蕉', '橙子'],
          chooseType: ChooseType.single,
          onSingleSelected: (String value) {
            setState(() {
              singleSelectedValue = value;
            });
          },
        ),
        
        // 多选示例
        DropdownChoose(
          list: ['红色', '蓝色', '绿色', '黄色'],
          chooseType: ChooseType.multiple,
          onMultipleSelected: (List<String> values) {
            setState(() {
              multipleSelectedValues = values;
            });
          },
        ),
        
        // 本地筛选示例
        DropdownChoose(
          list: ['北京', '上海', '广州', '深圳'],
          chooseType: ChooseType.single,
          filterable: true,
          onSingleSelected: (String value) {
            print('选择了城市: $value');
          },
        ),
        
        // 远程搜索示例
        DropdownChoose(
          remoteFetch: () async {
            return await searchFromServer();
          },
          chooseType: ChooseType.single,
          remote: true,
          onSingleSelected: (String value) {
            print('远程选择了: $value');
          },
        ),
      ],
    );
  }
}
```

## API 文档

### DropdownChoose

| 参数 | 类型 | 必需 | 默认值 | 描述 |
|------|------|------|--------|------|
| `list` | `List<String>?` | 否 | `null` | 本地数据列表 |
| `remoteFetch` | `Future<List<String>> Function()?` | 否 | `null` | 远程数据获取函数 |
| `chooseType` | `ChooseType` | 否 | `ChooseType.single` | 选择模式（单选/多选） |
| `onSingleSelected` | `Function(String)?` | 否 | `null` | 单选回调函数 |
| `onMultipleSelected` | `Function(List<String>)?` | 否 | `null` | 多选回调函数 |
| `filterable` | `bool` | 否 | `false` | 是否启用本地筛选 |
| `remote` | `bool` | 否 | `false` | 是否启用远程搜索 |

### ChooseType 枚举

- `ChooseType.single`: 单选模式
- `ChooseType.multiple`: 多选模式

## 功能说明

### 本地筛选 (filterable)

- 当 `filterable: true` 时，输入框会实时筛选本地数据
- 支持模糊匹配，不区分大小写
- 筛选结果会实时更新显示
- 不影响按钮显示

### 远程搜索 (remote)

- 当 `remote: true` 时，会显示搜索按钮
- 点击搜索按钮会调用 `remoteFetch` 函数获取新数据
- 支持加载状态显示

### 组合使用

- `filterable: true` + `chooseType: ChooseType.multiple`: 支持本地筛选的多选模式
- `remote: true` + `chooseType: ChooseType.multiple`: 支持远程搜索的多选模式
- `filterable: true` 和 `remote: true` 不能同时使用

## 注意事项

1. 必须传入 `list` 或 `remoteFetch` 中的一个
2. `filterable` 和 `remote` 不能同时使用
3. 使用 `remote: true` 时必须提供 `remoteFetch` 参数
4. 单选模式下，选择后会自动关闭弹窗
5. 多选模式下，需要点击"确认选择"按钮才会关闭弹窗
6. 多选模式下，显示文本会显示已选择的项目数量
7. 本地筛选功能会实时更新筛选结果
8. 远程搜索功能会显示加载状态

## 示例

运行示例应用：

```bash
cd example
flutter run
```

示例应用展示了：
- 单选模式的使用
- 多选模式的使用
- 本地筛选功能的使用
- 远程搜索功能的使用
- 各种回调函数的处理

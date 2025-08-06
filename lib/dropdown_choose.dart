import 'package:flutter/material.dart';

class DropdownChoose extends StatefulWidget {
  final List<String>? items;
  final Future<List<String>> Function()? fetchItems;

  const DropdownChoose({super.key, this.items, this.fetchItems});

  @override
  State<DropdownChoose> createState() => _DropdownChooseState();
}

class _DropdownChooseState extends State<DropdownChoose> {
  String? _selectedValue;
  List<String> _items = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.items != null) {
      _items = widget.items!;
    }
  }

  void _showDialog() async {
    if (widget.fetchItems != null) {
      setState(() {
        _isLoading = true;
      });

      try {
        final fetchedItems = await widget.fetchItems!();
        _items = fetchedItems;
      } catch (e) {
        // 处理错误情况
        print('获取数据失败: $e');
      } finally {
        setState(() {
          _isLoading = false;
        });
      }
    }

    if (_isLoading) return;
    if (!mounted) return;
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(10))),
      builder: (BuildContext context) {
        return Column(
          children: [
            // 顶部标题区域
            Container(
              padding: const EdgeInsets.all(10.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('请选择', style: TextStyle(fontWeight: FontWeight.w600)),
                  InkWell(onTap: () => Navigator.of(context).pop(), child: Icon(Icons.close)),
                ],
              ),
            ),
            // 内容展示区域
            Container(
              height: MediaQuery.of(context).size.height / 2,
              color: Colors.white,
              child: _items.isEmpty
                  ? const Center(child: Text('暂无数据'))
                  : ListView.builder(
                      itemCount: _items.length,
                      itemBuilder: (context, index) {
                        return ListTile(
                          title: Text(_items[index]),
                          onTap: () {
                            setState(() {
                              _selectedValue = _items[index];
                            });
                            Navigator.of(context).pop();
                          },
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _showDialog,
      child: Container(
        padding: const EdgeInsets.all(16.0),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey),
          borderRadius: BorderRadius.circular(8.0),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [Text(_selectedValue ?? '请选择选项'), Icon(Icons.arrow_drop_down)],
        ),
      ),
    );
  }
}

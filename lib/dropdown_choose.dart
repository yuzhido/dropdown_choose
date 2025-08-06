import 'package:flutter/material.dart';

// 公有数据结构
class SelectData<T> {
  final String label;
  final dynamic value;
  final T data;
  const SelectData({
    required this.label,
    required this.value,
    required this.data,
  });
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SelectData &&
          runtimeType == other.runtimeType &&
          value == other.value;
  @override
  int get hashCode => value.hashCode;
}

class DropdownChoose<T> extends StatefulWidget {
  final List<SelectData<T>>? list;
  final Future<List<SelectData<T>>> Function()? remoteFetch;
  final bool? multiple;
  final SelectData<T>? defaultValue;
  final Function(SelectData<T>)? onSingleSelected;
  final Function(List<SelectData<T>>)? onMultipleSelected;
  final bool filterable;
  final bool remote;

  const DropdownChoose({
    super.key,
    this.list,
    this.remoteFetch,
    this.multiple = false,
    this.defaultValue,
    this.onSingleSelected,
    this.onMultipleSelected,
    this.filterable = false,
    this.remote = false,
  });

  @override
  State<DropdownChoose<T>> createState() => _DropdownChooseState<T>();
}

class _DropdownChooseState<T> extends State<DropdownChoose<T>> {
  final TextEditingController _searchController = TextEditingController();
  SelectData<T>? _selectedValue;
  final List<SelectData<T>> _selectedValues = [];
  List<SelectData<T>> _list = [];
  List<SelectData<T>> _filteredList = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    assert(
      widget.list != null || widget.remoteFetch != null,
      'DropdownChoose: 必须传入list或remoteFetch中的一个',
    );
    assert(
      !(widget.filterable && widget.remote),
      'DropdownChoose: filterable和remote不能同时使用，filterable用于本地筛选，remote用于远程搜索',
    );
    assert(
      !widget.remote || widget.remoteFetch != null,
      'DropdownChoose: 使用remote时必须提供remoteFetch参数',
    );
    if (widget.list != null) {
      _list = widget.list!;
      _filteredList = _list;
      if (widget.multiple == false &&
          widget.defaultValue != null &&
          _list.contains(widget.defaultValue)) {
        _selectedValue = widget.defaultValue;
      }
      if (widget.multiple == true &&
          widget.defaultValue != null &&
          _list.contains(widget.defaultValue)) {
        _selectedValues.add(widget.defaultValue!);
      }
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(StateSetter updateState) {
    if (widget.filterable) {
      _filterLocalData();
      updateState(() {});
    }
  }

  void _filterLocalData() {
    final keyword = _searchController.text.toLowerCase().trim();
    if (keyword.isEmpty) {
      _filteredList = _list;
    } else {
      _filteredList = _list
          .where((item) => item.label.toLowerCase().contains(keyword))
          .toList();
    }
  }

  void _showDialog() async {
    if ((widget.list == null || widget.list!.isEmpty) &&
        widget.remoteFetch != null) {
      setState(() {
        _isLoading = true;
      });
      try {
        final list = await widget.remoteFetch!();
        _list = list;
        _filteredList = list;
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
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(10)),
      ),
      builder: (BuildContext context) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(10)),
            boxShadow: [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 10,
                offset: Offset(0, -2),
              ),
            ],
          ),
          child: StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return SizedBox(
                height: MediaQuery.of(context).size.height * 0.8,
                child: Column(
                  children: [
                    // 顶部标题区域
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        color: Colors.white,
                        border: Border(
                          bottom: BorderSide(
                            color: Colors.grey[100]!,
                            width: 1,
                          ),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            widget.multiple == false ? '请选择' : '请选择（可多选）',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF333333),
                            ),
                          ),
                          GestureDetector(
                            onTap: () => Navigator.of(context).pop(),
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.grey[100],
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Icon(
                                Icons.close,
                                size: 20,
                                color: Color(0xFF666666),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    // 搜索区域
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border(
                          bottom: BorderSide(
                            color: Colors.grey[100]!,
                            width: 1,
                          ),
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Container(
                              height: 44,
                              decoration: BoxDecoration(
                                color: Colors.grey[50],
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: Colors.grey[200]!),
                              ),
                              child: TextField(
                                controller: _searchController,
                                decoration: InputDecoration(
                                  hintText: widget.remote
                                      ? '请输入关键字搜索'
                                      : '请输入关键字筛选',
                                  hintStyle: TextStyle(
                                    color: Colors.grey[400],
                                    fontSize: 14,
                                  ),
                                  border: InputBorder.none,
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 14,
                                  ),
                                  prefixIcon: Icon(
                                    Icons.search,
                                    color: Colors.grey[400],
                                    size: 20,
                                  ),
                                ),
                                onChanged: (value) {
                                  _onSearchChanged(setState);
                                },
                              ),
                            ),
                          ),
                          if (widget.remote && widget.remoteFetch != null)
                            SizedBox(
                              height: 44,
                              child: ElevatedButton.icon(
                                onPressed: () async {
                                  try {
                                    setState(() {
                                      _isLoading = true;
                                    });
                                    final list = await widget.remoteFetch!();
                                    setState(() {
                                      _list = list;
                                      _filteredList = list;
                                    });
                                  } catch (e) {
                                    // ignore: avoid_print
                                    print('远程搜索失败: $e');
                                  } finally {
                                    setState(() {
                                      _isLoading = false;
                                    });
                                  }
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF007AFF),
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  elevation: 0,
                                ),
                                icon: const Icon(Icons.search, size: 18),
                                label: const Text(
                                  '搜索',
                                  style: TextStyle(fontSize: 14),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    // 选项列表
                    Expanded(
                      child: Container(
                        color: Colors.grey[50],
                        child: _isLoading
                            ? const Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    CircularProgressIndicator(
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        Color(0xFF007AFF),
                                      ),
                                    ),
                                    SizedBox(height: 16),
                                    Text(
                                      '加载中...',
                                      style: TextStyle(
                                        color: Color(0xFF666666),
                                        fontSize: 14,
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            : _filteredList.isEmpty
                            ? Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.search_off,
                                      size: 48,
                                      color: Colors.grey[400],
                                    ),
                                    const SizedBox(height: 16),
                                    Text(
                                      '暂无数据',
                                      style: TextStyle(
                                        color: Colors.grey[500],
                                        fontSize: 16,
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            : ListView.builder(
                                itemCount: _filteredList.length,
                                itemBuilder: (context, index) {
                                  final item = _filteredList[index];
                                  final isSelected = widget.multiple == false
                                      ? _selectedValue == item
                                      : _selectedValues.contains(item);
                                  return Container(
                                    margin: EdgeInsets.only(
                                      top: 12,
                                      right: 12,
                                      left: 12,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: isSelected
                                            ? const Color(0xFF007AFF)
                                            : Colors.grey[200]!,
                                      ),
                                      boxShadow: isSelected
                                          ? [
                                              BoxShadow(
                                                color: const Color(
                                                  0xFF007AFF,
                                                ).withValues(alpha: 0.1),
                                                blurRadius: 8,
                                                offset: const Offset(0, 2),
                                              ),
                                            ]
                                          : [
                                              BoxShadow(
                                                color: Colors.black.withValues(
                                                  alpha: 0.05,
                                                ),
                                                blurRadius: 4,
                                                offset: const Offset(0, 1),
                                              ),
                                            ],
                                    ),
                                    child: ListTile(
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                            horizontal: 16,
                                            vertical: 0,
                                          ),
                                      title: Text(
                                        item.label,
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: isSelected
                                              ? FontWeight.w600
                                              : FontWeight.normal,
                                          color: isSelected
                                              ? const Color(0xFF007AFF)
                                              : const Color(0xFF333333),
                                        ),
                                      ),
                                      leading: widget.multiple == true
                                          ? Checkbox(
                                              value: isSelected,
                                              activeColor: const Color(
                                                0xFF007AFF,
                                              ),
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(4),
                                              ),
                                              onChanged: (bool? value) {
                                                setState(() {
                                                  if (value == true) {
                                                    _selectedValues.add(item);
                                                  } else {
                                                    _selectedValues.remove(
                                                      item,
                                                    );
                                                  }
                                                });
                                              },
                                            )
                                          : widget.multiple == false
                                          ? Radio<SelectData<T>>(
                                              value: item,
                                              groupValue: _selectedValue,
                                              activeColor: const Color(
                                                0xFF007AFF,
                                              ),
                                              onChanged:
                                                  (SelectData<T>? value) {
                                                    setState(() {
                                                      _selectedValue = value;
                                                    });
                                                    if (value != null)
                                                      widget.onSingleSelected
                                                          ?.call(value);
                                                    Navigator.of(context).pop();
                                                  },
                                            )
                                          : null,
                                      onTap: () {
                                        if (widget.multiple == false) {
                                          setState(() {
                                            _selectedValue = item;
                                          });
                                          widget.onSingleSelected?.call(item);
                                          Navigator.of(context).pop();
                                        } else if (widget.multiple == true) {
                                          setState(() {
                                            if (_selectedValues.contains(
                                              item,
                                            )) {
                                              _selectedValues.remove(item);
                                            } else {
                                              _selectedValues.add(item);
                                            }
                                          });
                                        }
                                      },
                                    ),
                                  );
                                },
                              ),
                      ),
                    ),
                    // 多选模式下的确认按钮
                    if (widget.multiple == true)
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 15,
                          vertical: 15,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          border: Border(
                            top: BorderSide(color: Colors.grey[100]!, width: 1),
                          ),
                        ),
                        child: SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: ElevatedButton(
                            onPressed: _selectedValues.isEmpty
                                ? null
                                : () {
                                    widget.onMultipleSelected?.call(
                                      _selectedValues,
                                    );
                                    Navigator.of(context).pop();
                                  },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _selectedValues.isEmpty
                                  ? Colors.grey[300]
                                  : const Color(0xFF007AFF),
                              foregroundColor: _selectedValues.isEmpty
                                  ? Colors.grey[500]
                                  : Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 0,
                            ),
                            child: Text(
                              '确认选择 (${_selectedValues.length})',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: _showDialog,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.grey[200]!),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: widget.multiple == true
                  ? (_selectedValues.isEmpty
                        ? const Text(
                            '请选择选项',
                            style: TextStyle(
                              fontSize: 16,
                              color: Color(0xFF999999),
                            ),
                          )
                        : SizedBox(
                            height: 30,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: _selectedValues.length,
                              separatorBuilder: (context, idx) =>
                                  const SizedBox(width: 8),
                              itemBuilder: (context, idx) {
                                final val = _selectedValues[idx];
                                return Container(
                                  alignment: Alignment(0, 0),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 0,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFEEF4FF),
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      color: const Color(0xFF007AFF),
                                    ),
                                  ),
                                  child: Text(
                                    val.label,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      color: Color(0xFF007AFF),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ))
                  : Text(
                      _selectedValue?.label ?? '请选择选项',
                      style: TextStyle(
                        fontSize: 16,
                        color: _selectedValue != null
                            ? const Color(0xFF333333)
                            : const Color(0xFF999999),
                        fontWeight: _selectedValue != null
                            ? FontWeight.w500
                            : FontWeight.normal,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
            ),
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.keyboard_arrow_down,
                color: Colors.grey[600],
                size: 20,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

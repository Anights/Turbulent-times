import 'package:flutter/material.dart';

import '../ui/theme.dart';
import '../ui/widgets.dart';

class DataErrorPage extends StatelessWidget {
  const DataErrorPage({super.key, required this.errors});

  final List<String> errors;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('数据提示')),
      body: ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: errors.length + 3,
        itemBuilder: (context, index) {
          if (index == 0) {
            return const Row(
              children: [
                Icon(Icons.warning_amber_rounded, color: primary, size: 28),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    '以下数据文件解析失败，对应板块暂时留空，其他功能不受影响：',
                    style: TextStyle(fontSize: 15, height: 1.6, color: ink),
                  ),
                ),
              ],
            );
          }
          if (index <= errors.length) {
            return Padding(
              padding: const EdgeInsets.only(top: 14),
              child: ListCard(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: SelectableText(
                    errors[index - 1],
                    style: const TextStyle(
                      fontSize: 13,
                      height: 1.5,
                      fontFamily: 'monospace',
                      color: ink,
                    ),
                  ),
                ),
              ),
            );
          }
          if (index == errors.length + 1) {
            return const Padding(
              padding: EdgeInsets.only(top: 8),
              child: Text(
                '自查要点',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
              ),
            );
          }
          return const Padding(
            padding: EdgeInsets.only(top: 8),
            child: Text(
              '· 每个键值对之间用英文逗号分隔；数组或对象的最后一项后面不要留逗号。\n'
              '· 花括号、方括号、引号必须成对；先补全结构，再检查逗号。\n'
              '· 字符串内容里出现英文双引号时，要用 \\" 转义。\n'
              '· 修改后保存文件并重新构建 APK，即可恢复正常显示。',
              style: TextStyle(fontSize: 14, height: 1.8, color: sub),
            ),
          );
        },
      ),
    );
  }
}

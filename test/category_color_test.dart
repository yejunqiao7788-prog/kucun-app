import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kucun_app/design/tokens.dart';

void main() {
  test('分类配色是稳定哈希：同名同色、异名可分辨、越界不崩', () {
    expect(AppInk.categoryColor('52/53柜'), AppInk.categoryColor('52/53柜'));
    expect(AppInk.categoryColor(' 14号大库 '), AppInk.categoryColor('14号大库'),
        reason: '两端空白不改色，否则同一分类换个写法就变色');
    final Set<Color> seen = <Color>{
      for (final String name in <String>['52/53柜', '14号大库', '8号库1-2', '小库', '前厅', '仓库B', '快递区', '展示柜', '退货区', '新品区', 'A区', 'B区'])
        AppInk.categoryColor(name),
    };
    expect(seen.length, greaterThanOrEqualTo(6), reason: '12 个分类至少铺开 6 色，否则色板形同虚设');
    expect(seen.every((Color c) => c != Colors.transparent), isTrue);
  });

  test('无分类固定灰', () {
    expect(AppInk.categoryColor(''), AppInk.textTertiary);
    expect(AppInk.categoryColor('   '), AppInk.textTertiary);
  });
}

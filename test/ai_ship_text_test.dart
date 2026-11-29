import 'package:flutter_test/flutter_test.dart';
import 'package:kucun_app/data/entities.dart';
import 'package:kucun_app/screens/ai/local_query_engine.dart';

/// shipText 是对网页端 `ai_local.ts` answerOrders 的逐字复刻，
/// 基准文本取自业主 2026-11-29 贴的今日出货实际输出。
void main() {
  const Order shuang = Order(<String, Object?>{
    'id': 'a',
    'order_number': 'OUT-20261129-004',
    'type': 'outbound',
    'customer_name': 'Славка',
    'total_quantity': 3,
    'items': <Object?>[
      <String, Object?>{'product_name': '8号库1-2', 'product_sku': '1021', 'quantity': 1},
      <String, Object?>{'product_name': '8号库1-2', 'product_sku': '168', 'quantity': 1},
      <String, Object?>{'product_name': '小库', 'product_sku': '1025', 'quantity': 1},
    ],
  });
  const Order dianli = Order(<String, Object?>{
    'id': 'b',
    'order_number': 'OUT-20261129-003',
    'type': 'outbound',
    'customer_name': '店里',
    'total_quantity': 3,
    'notes': '自提',
    'items': <Object?>[
      <String, Object?>{'product_name': '14号大库', 'product_sku': '25703', 'quantity': 1},
      <String, Object?>{'product_name': '52/53柜', 'product_sku': 'CM8353-2', 'quantity': 1},
      <String, Object?>{'product_name': '14号大库', 'product_sku': '3988', 'quantity': 1},
    ],
  });

  test('单一类型：标题 + 汇总 + 每单 📄 块，与网页端逐字一致', () {
    expect(
      shipText('🚚 今日出货 (2026-11-29)', <Order>[shuang, dianli]),
      '🚚 今日出货 (2026-11-29)\n\n'
          '共 2 单 · 6 件\n\n'
          '📄 OUT-20261129-004 · Славка\n'
          '  3 项 · 3 件\n'
          '    · 8号库1-2（1021） × 1\n'
          '    · 8号库1-2（168） × 1\n'
          '    · 小库（1025） × 1\n\n'
          '📄 OUT-20261129-003 · 店里\n'
          '  3 项 · 3 件\n'
          '  备注：自提\n'
          '    · 14号大库（25703） × 1\n'
          '    · 52/53柜（CM8353-2） × 1\n'
          '    · 14号大库（3988） × 1',
    );
  });

  test('空结果给「— 无数据 —」而不是空串', () {
    expect(shipText('📥 今日入库 (2026-11-29)', <Order>[]), '📥 今日入库 (2026-11-29)\n\n— 无数据 —');
  });

  test('「一览」分 出库/入库 两段，空段写「无」', () {
    final Order inb = Order(<String, Object?>{
      'id': 'c',
      'order_number': 'IN-20261129-001',
      'type': 'inbound',
      'total_quantity': 5,
      'items': <Object?>[
        <String, Object?>{'product_name': '新品', 'product_sku': 'N1', 'quantity': 5},
      ],
    });
    expect(
      shipText('📅 今日订单一览 (2026-11-29)', <Order>[shuang, inb]),
      '📅 今日订单一览 (2026-11-29)\n\n'
          '— 出库 —\n'
          '共 1 单 · 3 件\n\n'
          '📄 OUT-20261129-004 · Славка\n'
          '  3 项 · 3 件\n'
          '    · 8号库1-2（1021） × 1\n'
          '    · 8号库1-2（168） × 1\n'
          '    · 小库（1025） × 1\n\n'
          '— 入库 —\n'
          '共 1 单 · 5 件\n\n'
          '📄 IN-20261129-001\n'
          '  1 项 · 5 件\n'
          '    · 新品（N1） × 5',
    );
  });

  test('没有标题（非订单意图）返回空串，界面上不出现复制卡', () {
    expect(shipText('', <Order>[shuang]), isEmpty);
  });
}

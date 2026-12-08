import 'package:flutter_test/flutter_test.dart';
import 'package:kucun_app/data/entities.dart';

void main() {
  const ProductHistoryEntry row = ProductHistoryEntry(<String, Object?>{
    'order_id': 'o-1',
    'order_number': 'OUT-20261129-004',
    'type': 'outbound',
    'order_date': '2026-11-29',
    'quantity': 3,
    'unit_price': 12.5,
    'subtotal': 37.5,
    'customer_name': 'Славка',
    'notes': '自提',
  });

  test('流水行读得出订单 id 与金额（服务端一直在给，App 之前没读）', () {
    expect(row.orderId, 'o-1');
    expect(row.orderNumber, 'OUT-20261129-004');
    expect(row.type, OrderType.outbound);
    expect(row.quantity, 3);
    expect(row.unitPrice, 12.5);
    expect(row.subtotal, 37.5);
    expect(row.notes, '自提');
  });

  test('新服务端回 page/pageSize/totalPages：翻页与 hasMore 正确', () {
    final Paged<ProductHistoryEntry> paged = Paged.of<ProductHistoryEntry>(
      <String, Object?>{
        'data': <Object?>[row.json],
        'count': 1,
        'page': 2,
        'pageSize': 50,
        'totalPages': 3,
      },
      ProductHistoryEntry.new,
    );
    expect(paged.rows, hasLength(1));
    expect(paged.page, 2);
    expect(paged.pageSize, 50);
    expect(paged.hasMore, isTrue, reason: '第 2 页 / 共 3 页 → 还该继续翻');
  });

  test('老服务端（没有分页键）退化成单页，不假装还有下一页', () {
    final Paged<ProductHistoryEntry> paged = Paged.of<ProductHistoryEntry>(
      <String, Object?>{'data': <Object?>[row.json], 'count': 1},
      ProductHistoryEntry.new,
    );
    expect(paged.page, 1);
    expect(paged.hasMore, isFalse);
  });
}

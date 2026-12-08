import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/formatters.dart';
import '../../core/l10n.dart';
import '../../data/entities.dart';
import '../../design/tokens.dart';
import '../../design/widgets/controls.dart';
import '../../design/widgets/paged_view.dart';
import '../../design/widgets/sheets.dart';
import '../../design/widgets/surfaces.dart';
import '../../shell/module_registry.dart';
import '../../state/app_state.dart';
import '../../state/list_controller.dart';
import '../orders/order_detail_screen.dart';

/// 商品的完整出入库流水（按订单行展开）。
///
/// 编辑页只给 8 行预览，这里 50 条一页翻到底：类型筛选走服务端（出库/入库各自
/// 真分页，不是把拿回来的行本地筛掉），每行可点进原订单。productId 与 sku 两路都传，
/// 软删后只剩 SKU 快照的那批行才不漏。
class ProductHistoryScreen extends StatefulWidget {
  const ProductHistoryScreen({super.key, required this.product});

  final Product product;

  @override
  State<ProductHistoryScreen> createState() => _ProductHistoryScreenState();
}

class _ProductHistoryScreenState extends State<ProductHistoryScreen> {
  static const int _pageSize = 50;

  OrderType? _only;

  late final ListController<ProductHistoryEntry> _list =
      ListController<ProductHistoryEntry>(
    fetch: (int page) async {
      final Paged<ProductHistoryEntry> res =
          await context.read<AppState>().repos.orders.productHistory(
                productId: widget.product.id,
                sku: widget.product.sku,
                page: page,
                limit: _pageSize,
                type: _only,
              );
      return FetchResult<ProductHistoryEntry>(
        rows: res.rows,
        hasMore: res.hasMore,
        stale: false,
      );
    },
  );

  @override
  void initState() {
    super.initState();
    unawaited(_list.load());
  }

  @override
  void dispose() {
    _list.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppState app = context.watch<AppState>();
    final L10n l10n = app.l10n;
    final String subtitle = app.productNameVisible && widget.product.name.isNotEmpty
        ? '${widget.product.sku} · ${widget.product.name}'
        : widget.product.sku;

    return Scaffold(
      body: Column(
        children: <Widget>[
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(Space.gutter, 6, Space.gutter, 10),
              child: Row(
                children: <Widget>[
                  RoundBackButton(accent: AppInk.products),
                  const HGap(10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          l10n.prodHistoryTitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: AppType.title,
                            fontWeight: AppType.heavy,
                            color: AppInk.products,
                            letterSpacing: -0.4,
                          ),
                        ),
                        Text(
                          subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          PillTabs<OrderType?>(
            values: const <OrderType?>[null, OrderType.outbound, OrderType.inbound],
            selected: _only,
            labelOf: (OrderType? type) => type == null
                ? l10n.commonAll
                : type == OrderType.inbound
                    ? l10n.ordInbound
                    : l10n.ordOutbound,
            onChanged: (OrderType? type) {
              if (type == _only) return;
              setState(() => _only = type);
              unawaited(_list.load());
            },
            accent: AppInk.products,
          ),
          const VGap(6),
          Expanded(
            child: PagedView<ProductHistoryEntry>(
              controller: _list,
              accent: AppInk.orders,
              emptyTitle: l10n.prodHistoryEmpty,
              emptyIcon: Icons.receipt_long_rounded,
              itemBuilder: (BuildContext context, ProductHistoryEntry row, int index) =>
                  _HistoryRow(row: row, currency: app.profile.currencySymbol),
            ),
          ),
        ],
      ),
    );
  }
}

class _HistoryRow extends StatelessWidget {
  const _HistoryRow({required this.row, required this.currency});

  final ProductHistoryEntry row;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final L10n l10n = L10n.of(Localizations.localeOf(context));
    final bool inbound = row.type == OrderType.inbound;
    final Color tint = inbound ? AppInk.finance : AppInk.products;
    final String note = (row.notes ?? '').trim();
    return TileRow(
      icon: inbound ? Icons.south_west_rounded : Icons.north_east_rounded,
      accent: tint,
      title: '${row.orderNumber} · '
          '${row.customerName.isEmpty ? l10n.commonNone : row.customerName}',
      subtitle: '${inbound ? l10n.ordInbound : l10n.ordOutbound} · ${Fmt.date(row.orderDate)}'
          '${note.isEmpty ? '' : ' · $note'}',
      // 数量带方向：入库是 +, 出库是 −，不用回头读副标题才分得清。
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: <Widget>[
          Text(
            '${inbound ? '+' : '−'}${Fmt.count(row.quantity)}',
            style: TextStyle(fontSize: AppType.head, fontWeight: AppType.heavy, color: tint),
          ),
          Text(
            Fmt.money(row.subtotal, symbol: currency),
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
      onTap: row.orderId.isEmpty
          ? null
          : () => pushSheet<void>(context, child: OrderDetailScreen(orderId: row.orderId)),
    );
  }
}

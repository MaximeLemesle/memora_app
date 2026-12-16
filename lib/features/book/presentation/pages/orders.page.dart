import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:memora_app/features/book/data/order.service.dart';
import 'package:memora_app/features/book/domain/order.dart';
import 'package:memora_app/features/book/domain/pricing.dart';
import 'package:memora_app/l10n/app_localizations.dart';
import 'package:url_launcher/url_launcher.dart';

class OrdersPage extends StatelessWidget {
  const OrdersPage({super.key});

  static String statusLabel(AppLocalizations l10n, OrderStatus status) {
    switch (status) {
      case OrderStatus.pendingPayment:
        return l10n.orderStatusPendingPayment;
      case OrderStatus.paid:
        return l10n.orderStatusPaid;
      case OrderStatus.inProduction:
        return l10n.orderStatusInProduction;
      case OrderStatus.shipped:
        return l10n.orderStatusShipped;
      case OrderStatus.delivered:
        return l10n.orderStatusDelivered;
      case OrderStatus.failed:
        return l10n.orderStatusFailed;
      case OrderStatus.canceled:
        return l10n.orderStatusCanceled;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.ordersTitle)),
      body: StreamBuilder<List<BookOrder>>(
        stream: OrderService().watchMyOrders(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text(l10n.errorGeneric('${snapshot.error}')));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          // Unpaid attempts stay hidden: they are abandoned payment sheets.
          final orders = snapshot.data!
              .where((o) => o.status != OrderStatus.pendingPayment)
              .toList();
          if (orders.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Text(l10n.ordersEmpty, textAlign: TextAlign.center),
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: orders.length,
            separatorBuilder: (context, index) => const Divider(),
            itemBuilder: (context, i) {
              final order = orders[i];
              final date = order.createdAt == null
                  ? ''
                  : DateFormat('d MMM y', locale).format(order.createdAt!);
              return ListTile(
                leading: const Icon(Icons.menu_book_rounded),
                title: Text(order.title),
                subtitle: Text(
                    '${statusLabel(l10n, order.status)}\n$date · ${order.copies} × · ${formatEuros(order.amountCents)}'),
                isThreeLine: true,
                trailing: order.trackingUrl == null
                    ? null
                    : TextButton(
                        onPressed: () => launchUrl(
                            Uri.parse(order.trackingUrl!),
                            mode: LaunchMode.externalApplication),
                        child: Text(l10n.orderTrack),
                      ),
              );
            },
          );
        },
      ),
    );
  }
}

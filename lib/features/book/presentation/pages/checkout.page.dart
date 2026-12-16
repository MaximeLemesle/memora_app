import 'package:flutter/material.dart';
import 'package:memora_app/core/services/analytics.service.dart';
import 'package:memora_app/features/book/data/order.service.dart';
import 'package:memora_app/features/book/domain/book.dart';
import 'package:memora_app/features/book/domain/order.dart';
import 'package:memora_app/features/book/domain/pricing.dart';
import 'package:memora_app/l10n/app_localizations.dart';

class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  final _form = GlobalKey<FormState>();
  final _service = OrderService();
  final _fields = {
    for (final k in [
      'first',
      'last',
      'line1',
      'line2',
      'post',
      'city',
      'email',
      'phone'
    ])
      k: TextEditingController(),
  };
  int _copies = 1;
  bool _firstOrder = false;
  String? _step;

  @override
  void initState() {
    super.initState();
    _service.isFirstOrder().then((v) {
      if (mounted) setState(() => _firstOrder = v);
    }).catchError((Object _) {});
  }

  @override
  void dispose() {
    for (final c in _fields.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pay(Book book, PriceQuote quote) async {
    if (!_form.currentState!.validate()) return;
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final address = ShippingAddress(
      firstName: _fields['first']!.text,
      lastName: _fields['last']!.text,
      addressLine1: _fields['line1']!.text,
      addressLine2: _fields['line2']!.text,
      postCode: _fields['post']!.text,
      city: _fields['city']!.text,
      email: _fields['email']!.text,
      phone: _fields['phone']!.text,
    );
    setState(() => _step = l10n.checkoutPreparing);
    try {
      final result = await _service.checkout(
          book: book, copies: _copies, address: address);
      if (result == CheckoutResult.paid) {
        await Analytics.paymentSheetCompleted(
            copies: _copies, amountCents: quote.totalCents);
        messenger.showSnackBar(SnackBar(content: Text(l10n.checkoutPaid)));
        navigator.pushNamedAndRemoveUntil(
            '/orders_page', ModalRoute.withName('/home_page'));
      } else {
        messenger.showSnackBar(SnackBar(content: Text(l10n.checkoutCanceled)));
      }
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.errorGeneric('$e'))));
    } finally {
      if (mounted) setState(() => _step = null);
    }
  }

  Widget _field(String key, String label,
      {String? Function(String)? check,
      TextInputType? keyboard,
      bool optional = false}) {
    final l10n = AppLocalizations.of(context);
    return TextFormField(
      controller: _fields[key],
      keyboardType: keyboard,
      enabled: _step == null,
      decoration:
          InputDecoration(labelText: label, border: const OutlineInputBorder()),
      validator: (value) {
        final v = (value ?? '').trim();
        if (v.isEmpty) return optional ? null : l10n.checkoutRequired;
        return check?.call(v);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final book = ModalRoute.of(context)!.settings.arguments as Book;
    final pricing = const BookPricing();
    final quote = pricing.quote(
        pages: book.printedPageCount, copies: _copies, firstOrder: _firstOrder);

    Widget line(String label, String value, {bool bold = false}) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Row(children: [
            Expanded(
                child: Text(label,
                    style: bold
                        ? theme.textTheme.titleSmall
                        : theme.textTheme.bodyMedium)),
            Text(value,
                style: bold
                    ? theme.textTheme.titleSmall
                    : theme.textTheme.bodyMedium),
          ]),
        );

    return Scaffold(
      appBar: AppBar(title: Text(l10n.checkoutTitle)),
      body: SafeArea(
        child: Form(
          key: _form,
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Text(book.title, style: theme.textTheme.titleMedium),
              Text(l10n.previewPageCount(book.printedPageCount),
                  style: theme.textTheme.bodySmall),
              const SizedBox(height: 24),
              Row(children: [
                Expanded(
                    child: Text(l10n.checkoutCopies,
                        style: theme.textTheme.titleSmall)),
                IconButton(
                  onPressed: _copies > 1 && _step == null
                      ? () => setState(() => _copies--)
                      : null,
                  icon: const Icon(Icons.remove_circle_outline),
                ),
                Text('$_copies', style: theme.textTheme.titleMedium),
                IconButton(
                  onPressed: _copies < 10 && _step == null
                      ? () => setState(() => _copies++)
                      : null,
                  icon: const Icon(Icons.add_circle_outline),
                ),
              ]),
              Text(l10n.checkoutCopiesHint, style: theme.textTheme.bodySmall),
              const SizedBox(height: 24),
              Text(l10n.checkoutDelivery, style: theme.textTheme.titleSmall),
              Text(l10n.checkoutFranceOnly, style: theme.textTheme.bodySmall),
              const SizedBox(height: 12),
              Wrap(runSpacing: 12, children: [
                Row(spacing: 12, children: [
                  Expanded(child: _field('first', l10n.checkoutFirstName)),
                  Expanded(child: _field('last', l10n.checkoutLastName)),
                ]),
                _field('line1', l10n.checkoutAddress1),
                _field('line2', l10n.checkoutAddress2, optional: true),
                Row(spacing: 12, children: [
                  SizedBox(
                    width: 130,
                    child: _field('post', l10n.checkoutPostcode,
                        keyboard: TextInputType.number,
                        check: (v) => ShippingAddress.isMainlandPostCode(v)
                            ? null
                            : l10n.checkoutInvalidPostcode),
                  ),
                  Expanded(child: _field('city', l10n.checkoutCity)),
                ]),
                _field('email', l10n.checkoutEmail,
                    keyboard: TextInputType.emailAddress,
                    check: (v) => ShippingAddress.isEmail(v)
                        ? null
                        : l10n.checkoutInvalidEmail),
                _field('phone', l10n.checkoutPhone,
                    keyboard: TextInputType.phone),
              ]),
              const SizedBox(height: 24),
              line(l10n.checkoutBookPrice(_copies, book.printedPageCount),
                  formatEuros(quote.subtotalCents)),
              if (quote.copiesDiscountCents > 0)
                line(
                    l10n.checkoutCopiesDiscount(
                        pricing.copiesDiscountPercent(_copies)),
                    '−${formatEuros(quote.copiesDiscountCents)}'),
              if (quote.firstOrderDiscountCents > 0)
                line(l10n.checkoutFirstOrderDiscount,
                    '−${formatEuros(quote.firstOrderDiscountCents)}'),
              line(l10n.checkoutShippingIncluded, formatEuros(0)),
              const Divider(),
              line(l10n.checkoutTotal, formatEuros(quote.totalCents),
                  bold: true),
              const SizedBox(height: 24),
              if (_step != null) ...[
                const LinearProgressIndicator(),
                const SizedBox(height: 8),
                Text(_step!,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall),
                const SizedBox(height: 12),
              ],
              FilledButton(
                onPressed: _step == null && OrderService.paymentsConfigured
                    ? () => _pay(book, quote)
                    : null,
                style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(52)),
                child: Text(l10n.checkoutPay(formatEuros(quote.totalCents))),
              ),
              const SizedBox(height: 12),
              Text(l10n.checkoutLegal, style: theme.textTheme.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/widgets.dart';

import '../services/khomsa_store.dart';

class KhomsaStoreScope extends InheritedNotifier<KhomsaStore> {
  final KhomsaStore store;

  const KhomsaStoreScope({super.key, required this.store, required super.child})
    : super(notifier: store);

  static KhomsaStore of(BuildContext context) {
    final scope = context
        .dependOnInheritedWidgetOfExactType<KhomsaStoreScope>();
    assert(scope != null, 'KhomsaStoreScope is missing above this widget.');
    return scope!.store;
  }
}

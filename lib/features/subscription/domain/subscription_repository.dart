abstract interface class SubscriptionRepository {
  Future<bool> isPro();
  Future<void> startTrial();
  Future<void> restorePurchases();
}

class DemoSubscriptionRepository implements SubscriptionRepository {
  var _isPro = false;

  @override
  Future<bool> isPro() async => _isPro;

  @override
  Future<void> startTrial() async {
    // Интерфейс оплаты заменяется RevenueCat без изменений UI-контрактов.
    _isPro = true;
  }

  @override
  Future<void> restorePurchases() async {
    // Реальное восстановление появится вместе с интеграцией RevenueCat.
  }
}

import 'package:flutter_test/flutter_test.dart';
import 'package:instorekiosk/main.dart';
import 'package:instorekiosk/models/models.dart';
import 'package:instorekiosk/repositories/price_repository.dart';
import 'package:instorekiosk/services/kiosk_service.dart';
import 'package:provider/provider.dart';

/// Hand-written fake so the smoke test renders the real kiosk UI without
/// touching secure storage, HTTP or Keycloak. The dummy [PriceRepository]
/// (same values as in `main.dart`) is never called: every method that
/// would reach the network or platform channels is a no-op, and all
/// getters return fixed values.
class _FakeKioskService extends KioskService {
  _FakeKioskService({
    bool isLoggedIn = false,
    String? userName,
    String? organization,
  })  : _isLoggedIn = isLoggedIn,
        _userName = userName,
        _organization = organization,
        super(
          PriceRepository(
            baseUrl: 'http://localhost:8080',
            channelId: 'global-b2b-sales-channel',
            countryKey: 'US',
            priceType: 'SALES_PRICE',
          ),
        );

  final bool _isLoggedIn;
  final String? _userName;
  final String? _organization;

  @override
  Product? get selectedProduct => products.first;

  @override
  int get quantity => 1;

  @override
  Price? get currentPrice =>
      Price(value: 12.34, currency: 'USD', taxIncluded: false);

  @override
  String? get rawPriceData => null;

  @override
  bool get isLoading => false;

  @override
  String? get error => null;

  @override
  bool get isLoggedIn => _isLoggedIn;

  @override
  String? get userName => _userName;

  @override
  String? get organization => _organization;

  @override
  Future<void> init() async {}

  @override
  Future<void> login() async {}

  @override
  Future<void> logout() async {}

  @override
  Future<void> updatePrice() async {}
}

Future<void> _pumpKiosk(WidgetTester tester, _FakeKioskService service) async {
  // KioskApp expects the KioskService provider that main() installs above
  // it; pumping KioskApp alone made context.watch<KioskService>() throw a
  // ProviderNotFoundException whose ErrorWidget overflowed the AppBar.
  await tester.pumpWidget(
    ChangeNotifierProvider<KioskService>.value(
      value: service,
      child: const KioskApp(),
    ),
  );
  await tester.pump();
}

void main() {
  testWidgets('Kiosk page shows title, login and product (smoke test)',
      (WidgetTester tester) async {
    await _pumpKiosk(tester, _FakeKioskService());

    expect(tester.takeException(), isNull);
    expect(find.text('🛒 In-Store Kiosk'), findsOneWidget);
    // "Login" appears in the AppBar and in the auth notice.
    expect(find.text('Login'), findsWidgets);
    expect(find.text('Industrial Torque Wrench 25Nm'), findsOneWidget);
    expect(find.text('12.34'), findsOneWidget);
    expect(find.text('USD'), findsOneWidget);
    expect(find.text('Add to Cart'), findsOneWidget);
    expect(find.text('Not logged in'), findsOneWidget);
  });

  testWidgets('Kiosk page shows user and logout when logged in',
      (WidgetTester tester) async {
    await _pumpKiosk(
      tester,
      _FakeKioskService(
        isLoggedIn: true,
        userName: 'Test User',
        organization: 'ACME',
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('🛒 In-Store Kiosk'), findsOneWidget);
    expect(find.text('👤 Test User'), findsOneWidget);
    expect(find.text('Logout'), findsOneWidget);
    expect(find.text('Logged in'), findsOneWidget);
    expect(find.text('Org: ACME'), findsOneWidget);
  });
}

import 'package:kpostal_web/kpostal_web.dart';
import 'package:material_ui/material_ui.dart';

void main() => runApp(const KpostalWebDemo());

/// Opens the search the way that fits the screen: a bottom sheet on phones,
/// a dialog on wider screens.
Future<KakaoAddress?> searchAddress(BuildContext context, {String? title}) {
  final isPhone = MediaQuery.sizeOf(context).width < 600;
  return isPhone
      ? showKakaoAddressBottomSheet(context, title: title ?? '주소 검색')
      : showKakaoAddressDialog(context, title: title ?? '주소 검색');
}

class KpostalWebDemo extends StatelessWidget {
  const KpostalWebDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'kpostal_web demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2F6FED)),
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
        ),
      ),
      home: const DemoHome(),
    );
  }
}

class DemoHome extends StatefulWidget {
  const DemoHome({super.key});

  @override
  State<DemoHome> createState() => _DemoHomeState();
}

class _DemoHomeState extends State<DemoHome> {
  int _index = 0;

  static const _pages = <({String label, IconData icon, Widget page})>[
    (label: '회원가입', icon: Icons.person_add_alt, page: SignUpDemo()),
    (label: '배송지', icon: Icons.local_shipping_outlined, page: ShippingDemo()),
    (label: '다이얼로그', icon: Icons.open_in_new, page: DialogDemo()),
    (label: '화면에 넣기', icon: Icons.view_sidebar_outlined, page: InlineDemo()),
  ];

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 840;
    final body = _pages[_index].page;
    return Scaffold(
      appBar: AppBar(title: const Text('kpostal_web 1.0.0')),
      body: wide
          ? Row(
              children: [
                NavigationRail(
                  selectedIndex: _index,
                  onDestinationSelected: (i) => setState(() => _index = i),
                  labelType: NavigationRailLabelType.all,
                  destinations: [
                    for (final p in _pages)
                      NavigationRailDestination(
                        icon: Icon(p.icon),
                        label: Text(p.label),
                      ),
                  ],
                ),
                const VerticalDivider(width: 1),
                Expanded(child: body),
              ],
            )
          : body,
      bottomNavigationBar: wide
          ? null
          : NavigationBar(
              selectedIndex: _index,
              onDestinationSelected: (i) => setState(() => _index = i),
              destinations: [
                for (final p in _pages)
                  NavigationDestination(icon: Icon(p.icon), label: p.label),
              ],
            ),
    );
  }
}

/// Keeps a page readable on wide screens.
class _Page extends StatelessWidget {
  const _Page({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topLeft,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: children,
          ),
        ),
      ),
    );
  }
}

class SignUpDemo extends StatefulWidget {
  const SignUpDemo({super.key});

  @override
  State<SignUpDemo> createState() => _SignUpDemoState();
}

class _SignUpDemoState extends State<SignUpDemo> {
  final _postCode = TextEditingController();
  final _address = TextEditingController();
  final _detail = TextEditingController();
  final _detailFocus = FocusNode();

  @override
  void dispose() {
    _postCode.dispose();
    _address.dispose();
    _detail.dispose();
    _detailFocus.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    final address = await searchAddress(context);
    if (address == null) return;
    _postCode.text = address.postCode;
    _address.text = address.roadAddress;
    _detailFocus.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    return _Page(
      children: [
        Text('회원가입', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 16),
        const TextField(decoration: InputDecoration(labelText: '이름')),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _postCode,
                readOnly: true,
                onTap: _search,
                decoration: const InputDecoration(labelText: '우편번호'),
              ),
            ),
            const SizedBox(width: 8),
            SizedBox(
              height: 56,
              child: FilledButton(
                onPressed: _search,
                child: const Text('주소 검색'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _address,
          readOnly: true,
          onTap: _search,
          decoration: const InputDecoration(labelText: '도로명 주소'),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _detail,
          focusNode: _detailFocus,
          decoration: const InputDecoration(labelText: '상세 주소'),
        ),
      ],
    );
  }
}

class ShippingDemo extends StatefulWidget {
  const ShippingDemo({super.key});

  @override
  State<ShippingDemo> createState() => _ShippingDemoState();
}

class _ShippingDemoState extends State<ShippingDemo> {
  KakaoAddress? _address;

  @override
  Widget build(BuildContext context) {
    final address = _address;
    return _Page(
      children: [
        Text('배송지', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: () async {
            final picked = await showKakaoAddressBottomSheet(
              context,
              title: '배송지 검색',
            );
            if (picked != null) setState(() => _address = picked);
          },
          icon: const Icon(Icons.search),
          label: Text(address == null ? '배송지 검색' : '배송지 바꾸기'),
        ),
        if (address != null) ...[
          const SizedBox(height: 16),
          _ResultTable(address: address),
        ],
      ],
    );
  }
}

class DialogDemo extends StatefulWidget {
  const DialogDemo({super.key});

  @override
  State<DialogDemo> createState() => _DialogDemoState();
}

class _DialogDemoState extends State<DialogDemo> {
  String _result = '아직 고른 주소가 없어요.';

  @override
  Widget build(BuildContext context) {
    return _Page(
      children: [
        Text('다이얼로그로 열기', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: () async {
            final address = await showKakaoAddressDialog(context);
            setState(() {
              _result = address == null
                  ? '닫았어요.'
                  : '${address.postCode} ${address.roadAddress}';
            });
          },
          child: const Text('showKakaoAddressDialog'),
        ),
        const SizedBox(height: 16),
        Text(_result),
      ],
    );
  }
}

class InlineDemo extends StatefulWidget {
  const InlineDemo({super.key});

  @override
  State<InlineDemo> createState() => _InlineDemoState();
}

class _InlineDemoState extends State<InlineDemo> {
  KakaoAddress? _address;

  @override
  Widget build(BuildContext context) {
    final address = _address;
    final search = KakaoAddressWidget(
      onComplete: (picked) => setState(() => _address = picked),
    );
    final result = address == null
        ? const Center(child: Text('왼쪽에서 주소를 고르면 여기에 결과가 보여요.'))
        : SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: _ResultTable(address: address),
          );
    final wide = MediaQuery.sizeOf(context).width >= 840;
    return wide
        ? Row(
            children: [
              Expanded(flex: 3, child: search),
              const VerticalDivider(width: 1),
              Expanded(flex: 2, child: result),
            ],
          )
        : Column(
            children: [
              Expanded(flex: 3, child: search),
              const Divider(height: 1),
              Expanded(flex: 2, child: result),
            ],
          );
  }
}

class _ResultTable extends StatelessWidget {
  const _ResultTable({required this.address});

  final KakaoAddress address;

  @override
  Widget build(BuildContext context) {
    final rows = <(String, String)>[
      ('postCode', address.postCode),
      ('roadAddress', address.roadAddress),
      ('jibunAddress', address.jibunAddress),
      ('buildingName', address.buildingName),
      ('roadAddressEng', address.roadAddressEng),
      ('sido / sigungu', '${address.sido} ${address.sigungu}'),
    ];
    return Card.outlined(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Table(
          columnWidths: const {0: IntrinsicColumnWidth()},
          children: [
            for (final (key, value) in rows)
              TableRow(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(0, 6, 16, 6),
                    child: Text(
                      key,
                      style: const TextStyle(fontFamily: 'monospace'),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Text(value.isEmpty ? '-' : value),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

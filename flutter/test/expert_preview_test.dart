import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hbb/common.dart';
import 'package:flutter_hbb/common/widgets/peers_view.dart';
import 'package:flutter_hbb/desktop/pages/connection_page.dart';
import 'package:flutter_hbb/desktop/widgets/expert_home.dart';
import 'package:flutter_hbb/generated_bridge.dart';
import 'package:flutter_hbb/models/platform_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

const _pt = {
  'ID': 'ID',
  'Password': 'Senha',
  'Settings': 'Configurações',
  'Connect': 'Conectar',
  'Transfer file': 'Transferir arquivos',
  'Recent sessions': 'Sessões recentes',
  'Favorites': 'Favoritos',
  'Discovered': 'Descoberto',
  'Ready': 'Pronto',
  'Copied': 'Copiado',
  'Refresh Password': 'Atualizar senha',
  'Close': 'Fechar',
  'Enter Remote ID': 'Informe o ID Remoto',
  'Install': 'Instalar',
  'install_tip': 'Devido ao UAC, o RustDesk não funciona corretamente como o lado remoto em alguns casos. Para evitar o UAC, por favor clique no botão abaixo para instalar o RustDesk no sistema.',
  'Search ID': 'Pesquisar ID',
  'Refresh': 'Atualizar',
  'Select': 'Selecionar',
  'Change view': 'Alterar visualização',
  'powered_by_me': 'Powered by RustDesk',
};

class _Client extends Fake implements RustdeskImpl {
  @override
  dynamic noSuchMethod(Invocation i) {
    final n = i.memberName.toString();
    if (n.contains('translate')) return super.noSuchMethod(i);
    debugPrint('sem resposta de teste: $n');
    return super.noSuchMethod(i);
  }

  @override
  bool isOutgoingOnly({dynamic hint}) => false;
  @override
  bool isIncomingOnly({dynamic hint}) => false;
  @override
  bool isCustomClient({dynamic hint}) => true;
  @override
  bool isDisableAb({dynamic hint}) => true;
  @override
  bool isDisableAccount({dynamic hint}) => true;
  @override
  bool isDisableGroupPanel({dynamic hint}) => true;
  @override
  bool mainIsInstalled({dynamic hint}) => true;
  @override
  bool mainIsOptionFixed({required String key, dynamic hint}) => false;
  @override
  String mainGetAppNameSync({dynamic hint}) => 'eXpert to Desk';
  @override
  String mainGetOptionSync({required String key, dynamic hint}) => '';
  @override
  Future<String> mainGetOption({required String key, dynamic hint}) async => '';
  @override
  String mainGetBuildinOption({required String key, dynamic hint}) => '';
  @override
  String mainGetLocalOption({required String key, dynamic hint}) => '';
  @override
  String getLocalFlutterOption({required String k, dynamic hint}) => '';
  @override
  Future<void> setLocalFlutterOption(
      {required String k, required String v, dynamic hint}) async {}
  @override
  String translate(
          {required String name, required String locale, dynamic hint}) =>
      _pt[name] ?? name;
  @override
  Future<String> mainGetLastRemoteId({dynamic hint}) async => '123456789';
  @override
  Future<String> mainGetCommon({required String key, dynamic hint}) async =>
      'false';
  @override
  Future<String> mainGetConnectStatus({dynamic hint}) async =>
      '{"status_num":1,"video_conn_count":0}';
  @override
  Future<bool> mainIsUsingPublicServer({dynamic hint}) async => false;
  @override
  Future<bool> mainCheckMouseTime({dynamic hint}) async => false;
  @override
  Future<void> mainLoadRecentPeers({dynamic hint}) async {}
  @override
  Future<void> mainLoadLanPeers({dynamic hint}) async {}
  @override
  Future<void> mainLoadFavPeers({dynamic hint}) async {}
  @override
  Future<void> queryOnlines({required List<String> ids, dynamic hint}) async {}
}

Future<void> _font(String family, String path) async {
  final f = File(path);
  if (!f.existsSync()) return;
  final bytes = f.readAsBytesSync();
  await (FontLoader(family)..addFont(Future.value(ByteData.view(bytes.buffer))))
      .load();
}

/// Draws the main window and the settings, so they can be looked at without
/// Windows: `flutter test --update-goldens test/expert_preview_test.dart`.
void main() {
  testWidgets('preview', (tester) async {
    isTest = true;
    final sdk = Platform.environment['FLUTTER_ROOT'] ?? '';
    final fonts = '$sdk/bin/cache/artifacts/material_fonts';
    await tester.runAsync(() async {
      for (final w in ['Regular', 'Medium', 'Bold']) {
        for (final f in ['Roboto', 'Segoe UI', 'WorkSans']) {
          await _font(f, '$fonts/Roboto-$w.ttf');
        }
      }
      await _font('MaterialIcons', '$fonts/MaterialIcons-Regular.otf');
      await _font('More', 'assets/more.ttf');
    });
    tester.view.physicalSize = const Size(1000, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    platformFFI.setBindingForTesting(_Client());
    await initGlobalFFI();
    Get.put<RxBool>(false.obs, tag: 'stop-service');
    gFFI.serverModel.serverId.text = '300 000 001';
    gFFI.serverModel.serverPasswd.text = 'k7m2qp';
    await tester.pumpWidget(GetMaterialApp(
      debugShowCheckedModeBanner: false,
      theme: MyTheme.lightTheme,
      home: ChangeNotifierProvider.value(
        value: gFFI.peerTabModel,
        child: Builder(
            builder: (c) => Material(
                color: ExpertColors.bg(c),
                child: const ConnectionPage(
                    header: ExpertHeader(), deviceCard: ExpertDeviceCard()))),
      ),
    ));
    await platformFFI.tryHandle({
      'name': LoadEvent.recent,
      'peers': jsonEncode([
        for (final p in ['recepcao', 'caixa', 'servidor', 'escritorio'])
          {
            'id': '3000${p.length}1234',
            'username': 'user',
            'hostname': p,
            'platform': 'Windows',
            'alias': '',
            'tags': [],
          }
      ])
    });
    await tester.runAsync(() => precacheImage(
        const AssetImage('assets/icon.png'),
        tester.element(find.byType(ExpertHeader))));
    await tester.pump(const Duration(seconds: 2));
    expect(tester.takeException(), isNull);
    await expectLater(find.byType(GetMaterialApp),
        matchesGoldenFile('preview/principal.png'));
    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(const Duration(seconds: 1));
    expect(tester.takeException(), isNull);
    await expectLater(find.byType(GetMaterialApp),
        matchesGoldenFile('preview/configuracoes.png'));
    await tester.pumpWidget(const SizedBox());
  }, variant: TargetPlatformVariant.only(TargetPlatform.windows));
}

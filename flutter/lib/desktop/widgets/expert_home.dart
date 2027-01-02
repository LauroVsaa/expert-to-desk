import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hbb/common.dart';
import 'package:flutter_hbb/common/widgets/dialog.dart';
import 'package:flutter_hbb/consts.dart';
import 'package:flutter_hbb/desktop/pages/desktop_home_page.dart';
import 'package:flutter_hbb/desktop/pages/desktop_setting_page.dart';
import 'package:flutter_hbb/desktop/pages/desktop_tab_page.dart';
import 'package:flutter_hbb/models/platform_model.dart';
import 'package:flutter_hbb/models/server_model.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

const expertSiteUrl = 'https://vps77380.publiccloud.com.br/expert/';

/// Colors of eXpert Info, so both programs look like one family.
class ExpertColors {
  static const navy = Color(0xFF132F4D);
  static const blue = Color(0xFF2A669F);

  static bool _dark(BuildContext c) =>
      Theme.of(c).brightness == Brightness.dark;
  static Color bg(BuildContext c) =>
      _dark(c) ? const Color(0xFF12171C) : const Color(0xFFF3F5F7);
  static Color panel(BuildContext c) =>
      _dark(c) ? const Color(0xFF1B2229) : Colors.white;
  static Color line(BuildContext c) =>
      _dark(c) ? const Color(0xFF2C3640) : const Color(0xFFDDE2E8);
  static Color ink(BuildContext c) =>
      _dark(c) ? const Color(0xFFE8EDF2) : const Color(0xFF17202A);
  static Color muted(BuildContext c) =>
      _dark(c) ? const Color(0xFF9AA8B6) : const Color(0xFF5D6B79);
  static Color accent(BuildContext c) =>
      _dark(c) ? const Color(0xFF4FB3D0) : const Color(0xFF0B6E8A);
  static Color onAccent(BuildContext c) =>
      _dark(c) ? const Color(0xFF06222B) : Colors.white;
}

const expertCardHeight = 208.0;

/// Security options stay behind the same check as the full settings page.
Future<void> expertUnlock(VoidCallback onUnlock) async {
  if (!bind.mainIsInstalled()) {
    onUnlock();
    return;
  }
  final pin = bind.mainGetUnlockPin();
  if (pin.isEmpty || isUnlockPinDisabled()) {
    if (await callMainCheckSuperUserPermission()) onUnlock();
  } else {
    checkUnlockPinDialog(pin, onUnlock);
  }
}

/// WhatsApp of the shop, with country and area code, digits only.
const expertSupportWhatsApp = '553732265076';

/// Terms of use, kept on the shop's site so the text can change without a new version.
const expertTermsUrl = 'https://www.expertnovaserrana.com/termos.html';

Widget expertTermsLink(BuildContext context) => MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () => launchUrl(Uri.parse(expertTermsUrl)),
        child: Text(
          'Termos de uso',
          style: TextStyle(
              fontSize: 11,
              color: ExpertColors.muted(context),
              decoration: TextDecoration.underline),
        ),
      ),
    );

Future<void> openExpertSupport() async {
  final id = gFFI.serverModel.serverId.text;
  final text =
      'Olá! Preciso de suporte. Meu ID no eXpert to Desk é: $id';
  final url = Uri.https('wa.me', '/$expertSupportWhatsApp', {'text': text});
  if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
    showToast(translate('Failed'));
  }
}

class ExpertHeader extends StatelessWidget {
  const ExpertHeader({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56,
      color: ExpertColors.navy,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          loadIcon(34),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  bind.mainGetAppNameSync(),
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      height: 1.1,
                      fontWeight: FontWeight.w700),
                ),
                const Text(
                  'Acesso remoto',
                  style: TextStyle(color: Color(0xFF9FC3DC), fontSize: 11.5),
                ),
              ],
            ),
          ),
          if (expertSupportWhatsApp.isNotEmpty)
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                elevation: 0,
                backgroundColor: const Color(0xFF1B7A3D),
                foregroundColor: Colors.white,
                minimumSize: const Size(0, 36),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8)),
              ),
              onPressed: openExpertSupport,
              icon: const Icon(Icons.support_agent, size: 18),
              label: const Text('Pedir suporte'),
            ).marginOnly(right: 8),
          TextButton.icon(
            style: TextButton.styleFrom(
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () => showExpertSettings(context),
            icon: const Icon(Icons.settings_outlined, size: 18),
            label: Text(translate('Settings')),
          ),
        ],
      ),
    );
  }
}

class ExpertCard extends StatelessWidget {
  final String title;
  final Widget child;
  const ExpertCard({Key? key, required this.title, required this.child})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: expertCardHeight,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: BoxDecoration(
        color: ExpertColors.panel(context),
        border: Border.all(color: ExpertColors.line(context)),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: ExpertColors.ink(context)),
          ),
          const SizedBox(height: 10),
          Expanded(child: child),
        ],
      ),
    );
  }
}

ButtonStyle expertPrimaryButton(BuildContext context) =>
    ElevatedButton.styleFrom(
      elevation: 0,
      backgroundColor: ExpertColors.accent(context),
      foregroundColor: ExpertColors.onAccent(context),
      minimumSize: const Size(0, 42),
      textStyle: Theme.of(context)
          .textTheme
          .bodyMedium
          ?.copyWith(fontSize: 15, fontWeight: FontWeight.w700),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    );

ButtonStyle expertButton(BuildContext context, {double height = 30}) =>
    OutlinedButton.styleFrom(
      backgroundColor: ExpertColors.panel(context),
      foregroundColor: ExpertColors.accent(context),
      side: BorderSide(color: ExpertColors.line(context)),
      minimumSize: Size(0, height),
      padding: const EdgeInsets.symmetric(horizontal: 10),
      textStyle: Theme.of(context)
          .textTheme
          .bodyMedium
          ?.copyWith(fontSize: 13, fontWeight: FontWeight.w600),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(7)),
    );

class ExpertDeviceCard extends StatefulWidget {
  const ExpertDeviceCard({Key? key}) : super(key: key);

  @override
  State<ExpertDeviceCard> createState() => _ExpertDeviceCardState();
}

class _ExpertDeviceCardState extends State<ExpertDeviceCard> {
  bool _permanentSet = false;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    final set =
        await bind.mainGetCommon(key: 'permanent-password-set') == 'true';
    if (mounted && set != _permanentSet) {
      setState(() => _permanentSet = set);
    }
  }

  void _definePassword(ServerModel model) =>
      expertUnlock(() => setPasswordDialog(notEmptyCallback: () async {
            if (model.verificationMethod == kUseTemporaryPassword) {
              await model.setVerificationMethod(kUseBothPasswords);
              await model.updatePasswordModel();
            }
            await _refresh();
          }));

  void _setUnattended(ServerModel model, bool on) {
    if (on && !_permanentSet) {
      _definePassword(model);
      return;
    }
    expertUnlock(() async {
      await model.setVerificationMethod(
          on ? kUseBothPasswords : kUseTemporaryPassword);
      await model.updatePasswordModel();
    });
  }

  void _copy(String text) {
    Clipboard.setData(ClipboardData(text: text));
    showToast(translate('Copied'));
  }

  Widget _label(BuildContext context, String text) => SizedBox(
        width: 48,
        child: Text(text,
            style:
                TextStyle(fontSize: 12.5, color: ExpertColors.muted(context))),
      );

  Widget _value(TextEditingController controller, double size) => Expanded(
        child: AnimatedBuilder(
          animation: controller,
          builder: (context, _) => FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              controller.text,
              style: TextStyle(
                  fontSize: size,
                  fontWeight: FontWeight.w700,
                  color: ExpertColors.ink(context)),
            ),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: gFFI.serverModel,
      child: Consumer<ServerModel>(builder: (context, model, _) {
        final showOneTime = model.approveMode != 'click' &&
            model.verificationMethod != kUsePermanentPassword;
        final unattended =
            _permanentSet && model.verificationMethod != kUseTemporaryPassword;
        return ExpertCard(
          title: 'Este computador',
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(children: [
                _label(context, translate('ID')),
                _value(model.serverId, 25),
                const SizedBox(width: 8),
                OutlinedButton.icon(
                  style: expertButton(context),
                  onPressed: () => _copy(model.serverId.text),
                  icon: const Icon(Icons.copy, size: 14),
                  label: const Text('Copiar'),
                ),
              ]),
              Row(children: [
                _label(context, translate('Password')),
                _value(model.serverPasswd, 20),
                if (showOneTime)
                  IconButton(
                    tooltip: translate('Refresh Password'),
                    iconSize: 18,
                    splashRadius: 16,
                    color: ExpertColors.muted(context),
                    onPressed: () => bind.mainUpdateTemporaryPassword(),
                    icon: const Icon(Icons.refresh),
                  ),
                OutlinedButton.icon(
                  style: expertButton(context),
                  onPressed: () => _definePassword(model),
                  icon: const Icon(Icons.key_outlined, size: 14),
                  label: const Text('Definir'),
                ),
              ]),
              Row(children: [
                Expanded(
                  child: Tooltip(
                    message:
                        'Permite entrar neste computador com a senha fixa, sem ninguém para aceitar',
                    child: Text('Acesso sem ninguém no local',
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            fontSize: 13, color: ExpertColors.ink(context))),
                  ),
                ),
                ExpertSwitch(
                  value: unattended,
                  onChanged: isOptionFixed(kOptionVerificationMethod)
                      ? null
                      : (v) => _setUnattended(model, v),
                ),
              ]),
            ],
          ),
        );
      }),
    );
  }
}

class ExpertSwitch extends StatelessWidget {
  final bool value;
  final ValueChanged<bool>? onChanged;
  const ExpertSwitch({Key? key, required this.value, required this.onChanged})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 44,
      height: 26,
      child: FittedBox(
        child: Switch(
          value: value,
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          activeColor: Colors.white,
          activeTrackColor: ExpertColors.accent(context),
          onChanged: onChanged,
        ),
      ),
    );
  }
}

void showExpertSettings(BuildContext context) {
  showGeneralDialog(
    context: context,
    barrierDismissible: true,
    barrierLabel: translate('Close'),
    barrierColor: Colors.black38,
    transitionDuration: const Duration(milliseconds: 160),
    pageBuilder: (_, __, ___) => const Align(
        alignment: Alignment.centerRight, child: _ExpertSettingsPanel()),
    transitionBuilder: (_, animation, __, child) => SlideTransition(
      position: Tween(begin: const Offset(1, 0), end: Offset.zero)
          .animate(CurvedAnimation(parent: animation, curve: Curves.easeOut)),
      child: child,
    ),
  );
}

class _ExpertSettingsPanel extends StatefulWidget {
  const _ExpertSettingsPanel({Key? key}) : super(key: key);

  @override
  State<_ExpertSettingsPanel> createState() => _ExpertSettingsPanelState();
}

class _ExpertSettingsPanelState extends State<_ExpertSettingsPanel> {
  final RxBool _block = false.obs;
  final _scrollController = ScrollController();
  bool _unlocked = !bind.mainIsInstalled();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _guard(Future<void> Function() change) {
    apply() async {
      await change();
      if (mounted) setState(() {});
    }

    if (_unlocked) {
      apply();
    } else {
      expertUnlock(() {
        _unlocked = true;
        apply();
      });
    }
  }

  Widget _row(String label, Widget trailing, {VoidCallback? onTap}) => InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 42),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
          child: Row(children: [
            Expanded(
                child: Text(label,
                    style: TextStyle(
                        fontSize: 13.5, color: ExpertColors.ink(context)))),
            const SizedBox(width: 8),
            trailing,
          ]),
        ),
      );

  /// An option of this computer: changing it needs the security check.
  Widget _server(String label, String key) {
    final fixed = isOptionFixed(key);
    final value = mainGetBoolOptionSync(key);
    toggle(bool v) => _guard(() async => await mainSetBoolOption(key, v));
    return _row(
        label, ExpertSwitch(value: value, onChanged: fixed ? null : toggle),
        onTap: fixed ? null : () => toggle(!value));
  }

  Widget _switch(String label, bool value, Future<void> Function(bool) set) {
    toggle(bool v) async {
      await set(v);
      if (mounted) setState(() {});
    }

    return _row(label, ExpertSwitch(value: value, onChanged: toggle),
        onTap: () => toggle(!value));
  }

  Widget _link(String label, VoidCallback onTap) => _row(
      label,
      Icon(Icons.chevron_right, size: 20, color: ExpertColors.muted(context)),
      onTap: onTap);

  Widget _section(String title, List<Widget> children) => Container(
        margin: const EdgeInsets.fromLTRB(12, 12, 12, 0),
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: ExpertColors.panel(context),
          border: Border.all(color: ExpertColors.line(context)),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 6),
              child: Text(title,
                  style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: ExpertColors.accent(context))),
            ),
            ...children,
            const SizedBox(height: 6),
          ],
        ),
      );

  void _openAll(SettingsTabKey page) {
    Navigator.of(context).pop();
    DesktopTabPage.onAddSetting(initialPage: page);
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return buildRemoteBlock(
      block: _block,
      mask: true,
      use: canBeBlocked,
      child: Material(
        color: ExpertColors.bg(context),
        child: SizedBox(
          width: 360,
          child: Column(children: [
            Container(
              height: 56,
              color: ExpertColors.navy,
              padding: const EdgeInsets.only(left: 18, right: 6),
              child: Row(children: [
                Expanded(
                    child: Text(translate('Settings'),
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.w700))),
                IconButton(
                  tooltip: translate('Close'),
                  splashRadius: 18,
                  color: Colors.white,
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close, size: 20),
                ),
              ]),
            ),
            Expanded(
              child: ListView(
                controller: _scrollController,
                padding: const EdgeInsets.only(bottom: 14),
                children: [
                  _section('Quem acessa este computador pode', [
                    _server('Usar teclado e mouse', kOptionEnableKeyboard),
                    _server('Copiar e colar', kOptionEnableClipboard),
                    _server('Transferir arquivos', kOptionEnableFileTransfer),
                    _server('Reiniciar o computador',
                        kOptionEnableRemoteRestart),
                    _server('Ouvir o som', kOptionEnableAudio),
                    _server('Ver a câmera', kOptionEnableCamera),
                    _server('Usar o terminal', kOptionEnableTerminal),
                    _server('Usar túnel TCP', kOptionEnableTunnel),
                    if (isWindows)
                      _server('Imprimir à distância',
                          kOptionEnableRemotePrinter),
                  ]),
                  _section('Rede', [
                    _server('Aparecer na rede local',
                        kOptionEnableLanDiscovery),
                    _server('Acesso direto por IP', kOptionDirectServer),
                    _link('Servidor e proxy',
                        () => _openAll(SettingsTabKey.network)),
                  ]),
                  _section('Segurança', [
                    _switch(
                        'Receber conexões',
                        !mainGetBoolOptionSync(kOptionStopService),
                        (v) async => await start_service(v)),
                    _link(
                        'Senhas e verificação em duas etapas',
                        () => _openAll(SettingsTabKey.safety)),
                  ]),
                  _section('Gravação', [
                    _server('Gravar quem acessa este computador',
                        kOptionAllowAutoRecordIncoming),
                    _switch(
                        'Gravar quando eu acesso outro',
                        mainGetLocalBoolOptionSync(
                            kOptionAllowAutoRecordOutgoing),
                        (v) async => await mainSetLocalBoolOption(
                            kOptionAllowAutoRecordOutgoing, v)),
                    _link('Pasta das gravações',
                        () => _openAll(SettingsTabKey.general)),
                  ]),
                  _section('Aparência', [
                    _switch(
                        'Tema escuro',
                        dark,
                        (v) => MyTheme.changeDarkMode(
                            v ? ThemeMode.dark : ThemeMode.light)),
                    _link('Idioma', () => _openAll(SettingsTabKey.general)),
                    _link('Qualidade da imagem e monitores',
                        () => _openAll(SettingsTabKey.display)),
                  ]),
                  _section('Mais', [
                    _link('Todas as opções',
                        () => _openAll(SettingsTabKey.general)),
                    _link('Sobre o ${bind.mainGetAppNameSync()}',
                        () => _openAll(SettingsTabKey.about)),
                  ]),
                ],
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';

/// Envolve o aplicativo para ocultar o conteúdo sensível com uma tela neutra
/// sempre que o app entrar em segundo plano ou no seletor de apps recentes
/// (`AppLifecycleState.inactive`, `hidden` ou `paused`).
///
/// No Android, recomenda-se complementar ativando `FLAG_SECURE` na `MainActivity`
/// após gerar os arquivos nativos com `flutter create`.
class PrivacyShieldWrapper extends StatefulWidget {
  const PrivacyShieldWrapper({
    super.key,
    required this.enabled,
    required this.child,
  });

  final bool enabled;
  final Widget child;

  @override
  State<PrivacyShieldWrapper> createState() => _PrivacyShieldWrapperState();
}

class _PrivacyShieldWrapperState extends State<PrivacyShieldWrapper>
    with WidgetsBindingObserver {
  bool _obscured = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!widget.enabled) {
      if (_obscured) setState(() => _obscured = false);
      return;
    }

    final bool shouldObscure = state == AppLifecycleState.inactive ||
        state == AppLifecycleState.hidden ||
        state == AppLifecycleState.paused;

    if (shouldObscure != _obscured) {
      setState(() => _obscured = shouldObscure);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool shielding = widget.enabled && _obscured;
    return Stack(
      children: <Widget>[
        ExcludeSemantics(
          excluding: shielding,
          child: widget.child,
        ),
        if (shielding)
          const Positioned.fill(
            key: Key('privacy_shield_overlay'),
            child: BlockSemantics(
              child: ColoredBox(
                color: Color(0xFFF5F5F7),
                child: Center(
                  child: Icon(
                    Icons.calculate_outlined,
                    size: 56,
                    color: Color(0xFFBDBDBD),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

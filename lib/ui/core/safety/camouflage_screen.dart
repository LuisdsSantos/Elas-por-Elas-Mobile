import 'package:material_ui/material_ui.dart';

/// Tela camuflada exibida imediatamente após o acionamento da Saída Rápida.
///
/// Funciona como uma calculadora comum e discreta, sem qualquer referência
/// visual ou textual ao Elas por Elas. Bloqueia o botão voltar do sistema
/// (`PopScope(canPop: false)`).
///
/// Para sair da camuflagem sem fechar o app, basta manter pressionado o botão `C`.
class CamouflageScreen extends StatefulWidget {
  const CamouflageScreen({
    super.key,
    required this.onUnlockRequested,
  });

  final VoidCallback onUnlockRequested;

  @override
  State<CamouflageScreen> createState() => _CamouflageScreenState();
}

class _CamouflageScreenState extends State<CamouflageScreen> {
  String _display = '0';
  double? _firstOperand;
  String? _operator;
  bool _shouldResetDisplay = false;

  void _onDigit(String digit) {
    setState(() {
      if (_shouldResetDisplay || _display == '0') {
        _display = digit == '.' ? '0.' : digit;
        _shouldResetDisplay = false;
      } else {
        if (digit == '.' && _display.contains('.')) return;
        if (_display.length >= 12) return;
        _display += digit;
      }
    });
  }

  void _onOperator(String op) {
    final double? current = double.tryParse(_display.replaceAll(',', '.'));
    if (current == null) return;
    setState(() {
      if (_firstOperand != null && _operator != null && !_shouldResetDisplay) {
        _firstOperand = _calculate(_firstOperand!, current, _operator!);
        _display = _formatNumber(_firstOperand!);
      } else {
        _firstOperand = current;
      }
      _operator = op;
      _shouldResetDisplay = true;
    });
  }

  void _onEquals() {
    final double? current = double.tryParse(_display.replaceAll(',', '.'));
    if (_firstOperand == null || _operator == null || current == null) return;
    setState(() {
      final double result = _calculate(_firstOperand!, current, _operator!);
      _display = _formatNumber(result);
      _firstOperand = null;
      _operator = null;
      _shouldResetDisplay = true;
    });
  }

  void _onClear() {
    setState(() {
      _display = '0';
      _firstOperand = null;
      _operator = null;
      _shouldResetDisplay = false;
    });
  }

  void _onToggleSign() {
    final double? current = double.tryParse(_display.replaceAll(',', '.'));
    if (current == null || current == 0) return;
    setState(() {
      _display = _formatNumber(-current);
    });
  }

  void _onPercent() {
    final double? current = double.tryParse(_display.replaceAll(',', '.'));
    if (current == null) return;
    setState(() {
      _display = _formatNumber(current / 100);
    });
  }

  double _calculate(double a, double b, String op) {
    return switch (op) {
      '+' => a + b,
      '-' => a - b,
      '×' => a * b,
      '÷' => b == 0 ? 0 : a / b,
      _ => b,
    };
  }

  String _formatNumber(double value) {
    if (value.isNaN || value.isInfinite) return '0';
    if (value == value.truncateToDouble()) {
      return value.toInt().toString();
    }
    return value
        .toStringAsFixed(6)
        .replaceFirst(RegExp(r'0+$'), '')
        .replaceFirst(RegExp(r'\.$'), '');
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Theme(
        data: ThemeData.dark(useMaterial3: true),
        child: Scaffold(
          backgroundColor: const Color(0xFF121212),
          body: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 20,
                    ),
                    alignment: Alignment.bottomRight,
                    child: Semantics(
                      container: true,
                      liveRegion: true,
                      label: 'Visor: $_display',
                      excludeSemantics: true,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerRight,
                        child: Text(
                          _display,
                          key: const Key('camouflage_display'),
                          style: const TextStyle(
                            fontSize: 64,
                            fontWeight: FontWeight.w300,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                  child: Column(
                    children: [
                      _buildRow(<_CalcBtn>[
                        _CalcBtn(
                          label: 'C',
                          bg: const Color(0xFF3A3A3C),
                          onTap: _onClear,
                          onLongPress: widget.onUnlockRequested,
                        ),
                        _CalcBtn(
                          label: '±',
                          bg: const Color(0xFF3A3A3C),
                          onTap: _onToggleSign,
                        ),
                        _CalcBtn(
                          label: '%',
                          bg: const Color(0xFF3A3A3C),
                          onTap: _onPercent,
                        ),
                        _CalcBtn(
                          label: '÷',
                          bg: const Color(0xFF2D6A4F),
                          onTap: () => _onOperator('÷'),
                        ),
                      ]),
                      const SizedBox(height: 12),
                      _buildRow(<_CalcBtn>[
                        _CalcBtn(label: '7', onTap: () => _onDigit('7')),
                        _CalcBtn(label: '8', onTap: () => _onDigit('8')),
                        _CalcBtn(label: '9', onTap: () => _onDigit('9')),
                        _CalcBtn(
                          label: '×',
                          bg: const Color(0xFF2D6A4F),
                          onTap: () => _onOperator('×'),
                        ),
                      ]),
                      const SizedBox(height: 12),
                      _buildRow(<_CalcBtn>[
                        _CalcBtn(label: '4', onTap: () => _onDigit('4')),
                        _CalcBtn(label: '5', onTap: () => _onDigit('5')),
                        _CalcBtn(label: '6', onTap: () => _onDigit('6')),
                        _CalcBtn(
                          label: '-',
                          bg: const Color(0xFF2D6A4F),
                          onTap: () => _onOperator('-'),
                        ),
                      ]),
                      const SizedBox(height: 12),
                      _buildRow(<_CalcBtn>[
                        _CalcBtn(label: '1', onTap: () => _onDigit('1')),
                        _CalcBtn(label: '2', onTap: () => _onDigit('2')),
                        _CalcBtn(label: '3', onTap: () => _onDigit('3')),
                        _CalcBtn(
                          label: '+',
                          bg: const Color(0xFF2D6A4F),
                          onTap: () => _onOperator('+'),
                        ),
                      ]),
                      const SizedBox(height: 12),
                      _buildRow(<_CalcBtn>[
                        _CalcBtn(
                          label: '0',
                          flex: 2,
                          onTap: () => _onDigit('0'),
                        ),
                        _CalcBtn(label: '.', onTap: () => _onDigit('.')),
                        _CalcBtn(
                          label: '=',
                          bg: const Color(0xFF2D6A4F),
                          onTap: _onEquals,
                        ),
                      ]),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _semanticLabelFor(String label) {
    return switch (label) {
      'C' => 'Limpar',
      '±' => 'Alternar sinal',
      '%' => 'Porcentagem',
      '÷' => 'Dividir',
      '×' => 'Multiplicar',
      '-' => 'Subtrair',
      '+' => 'Somar',
      '.' => 'Vírgula',
      '=' => 'Igual',
      _ => label,
    };
  }

  Widget _buildRow(List<_CalcBtn> buttons) {
    return Row(
      children: <Widget>[
        for (int i = 0; i < buttons.length; i++) ...<Widget>[
          if (i > 0) const SizedBox(width: 12),
          Expanded(
            flex: buttons[i].flex,
            child: Semantics(
              button: true,
              label: _semanticLabelFor(buttons[i].label),
              excludeSemantics: true,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 68),
                child: Material(
                  color: buttons[i].bg,
                  borderRadius: BorderRadius.circular(18),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: buttons[i].onTap,
                    onLongPress: buttons[i].onLongPress,
                    child: Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: Text(
                            buttons[i].label,
                            style: const TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.w500,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _CalcBtn {
  const _CalcBtn({
    required this.label,
    required this.onTap,
    this.onLongPress,
    this.bg = const Color(0xFF242426),
    this.flex = 1,
  });

  final String label;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final Color bg;
  final int flex;
}

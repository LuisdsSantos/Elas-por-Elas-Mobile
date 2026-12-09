import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/emergency_banner.dart';
import '../../../core/widgets/quick_exit_button.dart';

/// Tela institucional "Quem Somos", limites da plataforma e FAQ (US-03.3),
/// fiel a `html/quem-somos.html` e `html/index.html#faq`.
class AboutView extends StatefulWidget {
  const AboutView({super.key});

  @override
  State<AboutView> createState() => _AboutViewState();
}

class _AboutViewState extends State<AboutView> {
  int? _openFaqIndex;

  static const List<String> _team = <String>[
    'Luis Fernando',
    'Lucas Winicios',
    'Lucas Nascimento',
    'Júlio César',
    'Kauã Pereira',
    'Maria Eduarda',
    'Ariel',
  ];

  static const List<Color> _teamColors = <Color>[
    AppColors.coralDark,
    AppColors.catCentroReferencia,
    AppColors.roxoEscuro,
    AppColors.marrom,
    AppColors.catDefensoria,
  ];

  static const List<_FaqEntry> _faqs = <_FaqEntry>[
    _FaqEntry(
      question: 'Preciso criar uma conta para ser acolhida?',
      answer:
          'Não. Você pode responder ao formulário, consultar o mapa de postos próximos e entrar em contato com as voluntárias direto, sem cadastro e sem informar nome ou e-mail. Criar conta é opcional (para guardar favoritos em Meu apoio) ou para profissionais voluntárias.',
    ),
    _FaqEntry(
      question: 'Sou psicóloga ou advogada e quero ajudar. Como faço?',
      answer:
          'Acesse a opção "Quero ser voluntária" e crie sua conta informando sua área de atuação e registro profissional. Seu perfil passa a aparecer na busca depois que a equipe verificar suas credenciais.',
    ),
    _FaqEntry(
      question: 'O aplicativo salva minha localização ou o que eu respondi?',
      answer:
          'Não. As respostas do formulário ficam apenas no seu aparelho durante o uso e nunca são enviadas como relato. Sua localização GPS nunca é salva no servidor — e você sempre pode marcar a origem manualmente no mapa.',
    ),
    _FaqEntry(
      question: 'Como funciona o botão "Saída rápida"?',
      answer:
          'Ao tocar em "Saída rápida", sua sessão é encerrada na hora e o aplicativo troca imediatamente para uma tela de calculadora comum. Para voltar sem fechar o app, mantenha pressionado o botão C da calculadora.',
    ),
  ];

  String _initials(String name) {
    final List<String> parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Quem somos'),
        actions: const <Widget>[
          Padding(
            padding: EdgeInsets.only(right: 12),
            child: QuickExitButton(compact: true),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        children: <Widget>[
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.lilasClaro,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Informação para que nenhuma mulher fique sem saber onde buscar apoio.',
                  style: text.headlineMedium,
                ),
                const SizedBox(height: 10),
                Text(
                  'O Elas por Elas conecta mulheres de Pernambuco aos serviços '
                  'de apoio perto de onde vivem: unidades públicas, como delegacias '
                  'e centros de referência, e profissionais voluntárias verificadas.',
                  style: text.bodyMedium,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Por que existimos
          Text('Por que existimos', style: text.titleLarge),
          const SizedBox(height: 8),
          Text(
            'Muitas mulheres que precisam de orientação não sabem qual serviço '
            'procurar, onde ele funciona e como acessá-lo. Reunimos informações '
            'verificadas em um só lugar, organizadas por município, bairro e tipo de atendimento.',
            style: text.bodyMedium,
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: AppColors.coralSoft,
              borderRadius: BorderRadius.all(Radius.circular(18)),
              border: Border(
                left: BorderSide(color: AppColors.coral, width: 4),
              ),
            ),
            child: Text(
              '“Encontrar ajuda deve ser simples.”',
              style: text.titleMedium?.copyWith(color: AppColors.marrom),
            ),
          ),
          const SizedBox(height: 22),

          // Limites claros
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.superficieSuave,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.roxoClaro),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'O que a plataforma não faz',
                  style: text.titleMedium?.copyWith(
                    color: AppColors.roxoEscuro,
                  ),
                ),
                const SizedBox(height: 8),
                const _BulletLine('Não registra denúncias ou boletins de ocorrência.'),
                const _BulletLine(
                  'Não realiza atendimento clínico ou jurídico diretamente: quem atende são os serviços e profissionais da rede.',
                ),
                const _BulletLine(
                  'Não coleta relatos, documentos ou dados sobre agressores.',
                ),
                const _BulletLine(
                  'Não substitui os canais oficiais. Em perigo imediato, ligue 190. Para orientação 24h, ligue 180.',
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),

          // FAQ (Accordion exclusivo)
          Text('Perguntas frequentes', style: text.titleLarge),
          const SizedBox(height: 10),
          for (int i = 0; i < _faqs.length; i++) ...<Widget>[
            _FaqAccordionTile(
              key: Key('faq_item_$i'),
              entry: _faqs[i],
              isOpen: _openFaqIndex == i,
              onToggle: () {
                setState(() {
                  _openFaqIndex = _openFaqIndex == i ? null : i;
                });
              },
            ),
            const SizedBox(height: 8),
          ],
          const SizedBox(height: 16),

          // Equipe
          Text('Quem faz o Elas por Elas', style: text.titleLarge),
          const SizedBox(height: 6),
          Text(
            'Projeto acadêmico criado por estudantes de tecnologia para ampliar '
            'o acesso à rede de proteção às mulheres em Pernambuco.',
            style: text.bodyMedium,
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              for (int i = 0; i < _team.length; i++)
                Chip(
                  avatar: ExcludeSemantics(
                    child: CircleAvatar(
                      backgroundColor: _teamColors[i % _teamColors.length],
                      child: Text(
                        _initials(_team[i]),
                        style: const TextStyle(
                          color: AppColors.branco,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  label: Text(_team[i]),
                ),
            ],
          ),
          const SizedBox(height: 22),
          const EmergencyBanner(),
        ],
      ),
    );
  }
}

class _BulletLine extends StatelessWidget {
  const _BulletLine(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Padding(
            padding: EdgeInsets.only(top: 6),
            child: Icon(Icons.circle, size: 7, color: AppColors.coralDark),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(text, style: Theme.of(context).textTheme.bodyMedium),
          ),
        ],
      ),
    );
  }
}

class _FaqEntry {
  const _FaqEntry({required this.question, required this.answer});

  final String question;
  final String answer;
}

class _FaqAccordionTile extends StatelessWidget {
  const _FaqAccordionTile({
    super.key,
    required this.entry,
    required this.isOpen,
    required this.onToggle,
  });

  final _FaqEntry entry;
  final bool isOpen;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;

    return Semantics(
      button: true,
      expanded: isOpen,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.branco,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isOpen ? AppColors.roxoEscuro : AppColors.roxoClaro,
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onToggle,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        entry.question,
                        style: text.titleSmall?.copyWith(
                          color: AppColors.roxoEscuro,
                        ),
                      ),
                    ),
                    Icon(
                      isOpen
                          ? Icons.keyboard_arrow_up_rounded
                          : Icons.keyboard_arrow_down_rounded,
                      color: AppColors.roxoEscuro,
                    ),
                  ],
                ),
                if (isOpen) ...<Widget>[
                  const SizedBox(height: 8),
                  Text(entry.answer, style: text.bodyMedium),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

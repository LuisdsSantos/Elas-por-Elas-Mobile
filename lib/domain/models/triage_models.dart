/// Nó de pergunta da árvore de triagem (9 perguntas Sim/Não).
class TriageQuestion {
  const TriageQuestion({
    required this.id,
    required this.texto,
    required this.ajuda,
    required this.proximoSeSim,
    required this.proximoSeNao,
  });

  final String id;
  final String texto;
  final String ajuda;
  final String proximoSeSim;
  final String proximoSeNao;
}

/// Recomendação final da árvore de triagem, alinhada a `ARVORE.resultados` em `buscar.js`.
class TriageOutcome {
  const TriageOutcome({
    required this.id,
    required this.titulo,
    required this.texto,
    required this.tiposServico,
    this.rotuloServico,
    this.excluirTipos = const <String>[],
    this.urgente = false,
  });

  final String id;
  final String titulo;
  final String texto;
  final List<String> tiposServico;
  final String? rotuloServico;
  final List<String> excluirTipos;
  final bool urgente;

  String get resumoServico => rotuloServico ?? titulo.toLowerCase();
}

class AlimentoRegistado {
  final int id;
  final int idHabitacao;
  final String nome;
  final num quantidade;
  final String unidade;
  final DateTime validade;
  final String estado;

  /// Representa um lote de um produto numa habitação.
  const AlimentoRegistado({
    required this.id,
    required this.idHabitacao,
    required this.nome,
    required this.quantidade,
    required this.unidade,
    required this.validade,
    required this.estado,
  });

  /// Indica se o lote ainda faz parte do inventário da casa.
  bool disponivelEm(int habitacao) {
    return idHabitacao == habitacao && estado == 'disponivel' && quantidade > 0;
  }

  /// Ordena por validade e usa o identificador em caso de empate.
  int compararValidade(AlimentoRegistado outro) {
    final ordem = validade.compareTo(outro.validade);
    return ordem == 0 ? id.compareTo(outro.id) : ordem;
  }
}

class Despensa {
  final List<AlimentoRegistado> alimentos;

  /// Agrupa os lotes disponíveis para consulta.
  const Despensa(this.alimentos);

  /// Lista os alimentos da casa pela ordem em que perdem a validade.
  List<AlimentoRegistado> listar(int idHabitacao) {
    final resultado = alimentos.where((a) => a.disponivelEm(idHabitacao)).toList();
    resultado.sort((a, b) => a.compararValidade(b));
    return resultado;
  }
}

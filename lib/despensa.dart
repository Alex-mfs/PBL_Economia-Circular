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

class Consumo {
  final int idUtilizador;
  final int idAlimento;
  final num quantidade;
  final DateTime data;

  const Consumo(this.idUtilizador, this.idAlimento, this.quantidade, this.data);
}

class Despensa {
  final List<AlimentoRegistado> alimentos;

  final List<Consumo> consumos;

  const Despensa(this.alimentos, {this.consumos = const []});

  Despensa adicionar({
    required int idHabitacao,
    required String nome,
    required num quantidade,
    required String unidade,
    required DateTime validade,
  }) {
    if (nome.trim().isEmpty) throw ArgumentError('Indica o alimento.');
    _centesimos(quantidade);
    if (unidade == 'un.' && quantidade != quantidade.round()) {
      throw ArgumentError('Indica unidades inteiras.');
    }

    var id = 1;
    for (final lote in alimentos) {
      if (lote.id >= id) id = lote.id + 1;
    }
    final novo = AlimentoRegistado(
      id: id,
      idHabitacao: idHabitacao,
      nome: nome.trim(),
      quantidade: quantidade,
      unidade: unidade,
      validade: validade,
      estado: 'disponivel',
    );
    return Despensa([...alimentos, novo], consumos: consumos);
  }

  /// Devolve a despensa atualizada com o consumo na unidade do lote.
  Despensa consumir({
    required int idHabitacao,
    required int idAlimento,
    required int idUtilizador,
    required num quantidade,
  }) {
    final indice = alimentos.indexWhere(
      (a) => a.id == idAlimento && a.disponivelEm(idHabitacao),
    );
    if (indice == -1) throw StateError('Lote indisponível nesta habitação.');

    final lote = alimentos[indice];
    final restante = _centesimos(lote.quantidade) - _centesimos(quantidade);
    if (restante < 0) throw ArgumentError('Quantidade superior à disponível.');

    final lotes = List.of(alimentos);
    lotes[indice] = AlimentoRegistado(
      id: lote.id,
      idHabitacao: lote.idHabitacao,
      nome: lote.nome,
      quantidade: restante / 100,
      unidade: lote.unidade,
      validade: lote.validade,
      estado: restante == 0 ? 'consumido' : 'disponivel',
    );
    final consumo = Consumo(idUtilizador, idAlimento, quantidade, DateTime.now());
    return Despensa(lotes, consumos: [...consumos, consumo]);
  }

  static int _centesimos(num valor) {
    if (!valor.isFinite || valor <= 0 || valor > 99999999.99) {
      throw ArgumentError.value(valor, 'quantidade');
    }
    final centesimos = (valor * 100).round();
    if (centesimos / 100 != valor) {
      throw ArgumentError('Indica no máximo duas casas decimais.');
    }
    return centesimos;
  }

  /// Lista os alimentos da casa pela ordem em que perdem a validade.
  List<AlimentoRegistado> listar(int idHabitacao) {
    final resultado = alimentos.where((a) => a.disponivelEm(idHabitacao)).toList();
    resultado.sort((a, b) => a.compararValidade(b));
    return resultado;
  }
}

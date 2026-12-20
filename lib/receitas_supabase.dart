class SugestaoReceita {
  final int idReceita;
  final String titulo;
  final DateTime primeiraValidade;
  final int ingredientesDisponiveis;
  final int totalIngredientes;

  SugestaoReceita.fromJson(Map<String, dynamic> dados)
    : idReceita = dados['id_receita'] as int,
      titulo = dados['titulo'] as String,
      primeiraValidade = DateTime.parse(dados['primeira_validade'] as String),
      ingredientesDisponiveis = dados['ingredientes_disponiveis'] as int,
      totalIngredientes = dados['total_ingredientes'] as int;

  int get ingredientesEmFalta => totalIngredientes - ingredientesDisponiveis;
}

class ReceitasSupabase {
  final Future<List<dynamic>> Function(String, {Map<String, dynamic>? params})
  rpc;

  const ReceitasSupabase(this.rpc);

  /// Receitas que aproveitam pelo menos um lote a expirar no prazo indicado.
  Future<List<SugestaoReceita>> sugerir(int idHabitacao, int dias) async {
    if (dias < 0) throw ArgumentError.value(dias, 'dias');

    final dados = await rpc(
      'sugerir_receitas',
      params: {'p_habitacao': idHabitacao, 'p_dias': dias},
    );
    return dados
        .cast<Map<String, dynamic>>()
        .map(SugestaoReceita.fromJson)
        .toList();
  }
}

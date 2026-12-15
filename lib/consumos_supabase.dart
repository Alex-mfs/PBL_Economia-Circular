import 'despensa.dart';

class ConsumosSupabase {
  final Future<dynamic> Function(String, {Map<String, dynamic>? params}) rpc;

  const ConsumosSupabase(this.rpc);

  /// Usa o utilizador da sessão e o saldo confirmado pela base de dados.
  Future<({Consumo consumo, num restante})> registar({
    required int idHabitacao,
    required int idAlimento,
    required num quantidade,
  }) async {
    final dados = await rpc('registar_consumo', params: {
      'p_habitacao': idHabitacao,
      'p_alimento': idAlimento,
      'p_quantidade': quantidade,
    });

    final consumo = Consumo(
      dados['id_utilizador'] as int,
      dados['id_alimento'] as int,
      dados['quantidade'] as num,
      DateTime.parse(dados['data_movimento'] as String),
    );
    return (consumo: consumo, restante: dados['restante'] as num);
  }
}

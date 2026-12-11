import 'utilizador.dart';

class AlertaValidade {
  final int idAlimento;
  final String nome;
  final DateTime validade;
  final int diasRestantes;

  const AlertaValidade({
    required this.idAlimento,
    required this.nome,
    required this.validade,
    required this.diasRestantes,
  });

  factory AlertaValidade.fromJson(Map<String, dynamic> dados) {
    return AlertaValidade(
      idAlimento: dados['id_alimento'] as int,
      nome: dados['nome'] as String,
      validade: DateTime.parse(dados['data_validade'] as String),
      diasRestantes: dados['dias_restantes'] as int,
    );
  }

  String get mensagem {
    if (diasRestantes < 0) return 'Fora de prazo';
    if (diasRestantes == 0) return 'Expira hoje';
    if (diasRestantes == 1) return 'Expira amanhã';
    return 'Expira em $diasRestantes dias';
  }
}

class AlertasValidade {
  final Future<List<dynamic>> Function(String, {Map<String, dynamic>? params}) rpc;

  const AlertasValidade(this.rpc);

  Future<List<AlertaValidade>> listarPara(Utilizador utilizador, int idHabitacao) async {
    if (!utilizador.alertasAtivos) return [];
    return listar(idHabitacao, utilizador.antecedenciaAlertasDias);
  }

  Future<List<AlertaValidade>> listar(int idHabitacao, int dias) async {
    if (dias < 0) {
      throw ArgumentError.value(dias, 'dias', 'A antecedência não pode ser negativa');
    }

    final dados = await rpc('alimentos_a_expirar', params: {
      'p_habitacao': idHabitacao,
      'p_dias': dias,
    });

    return dados
        .map((linha) => AlertaValidade.fromJson(linha as Map<String, dynamic>))
        .toList();
  }
}

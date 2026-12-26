class PrimeiroAcesso {
  final Future<dynamic> Function(String, {Map<String, dynamic>? params}) rpc;

  const PrimeiroAcesso(this.rpc);

  /// Chamar após confirmar o email e iniciar sessão.
  Future<({int idUtilizador, int idHabitacao})> iniciar({
    required String nome,
    required String casa,
  }) async {
    if (nome.trim().isEmpty || casa.trim().isEmpty) {
      throw ArgumentError('Indica o nome e a habitação.');
    }

    final dados = await rpc('primeiro_acesso', params: {
      'p_nome': nome.trim(),
      'p_casa': casa.trim(),
    });
    return (
      idUtilizador: dados['id_utilizador'] as int,
      idHabitacao: dados['id_habitacao'] as int,
    );
  }
}

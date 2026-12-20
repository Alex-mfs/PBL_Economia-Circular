import '../lib/receitas_supabase.dart';

Future<void> main() async {
  final receitas = ReceitasSupabase((nome, {params}) async {
    assert(nome == 'sugerir_receitas');
    assert(params!['p_dias'] == 0);
    if (params!['p_habitacao'] != 1) return [];
    return [
      {
        'id_receita': 1,
        'titulo': 'Arroz de lentilhas',
        'primeira_validade': '2026-12-20',
        'ingredientes_disponiveis': 1,
        'total_ingredientes': 2,
      },
    ];
  });

  final sugestao = (await receitas.sugerir(1, 0)).single;
  assert(sugestao.ingredientesEmFalta == 1);
  assert(sugestao.primeiraValidade == DateTime(2026, 12, 20));
  assert((await receitas.sugerir(2, 0)).isEmpty);

  try {
    await receitas.sugerir(1, -1);
    throw StateError('Aceitou um prazo negativo');
  } on ArgumentError {
    return;
  }
}

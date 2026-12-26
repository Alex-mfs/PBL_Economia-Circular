import '../lib/primeiro_acesso.dart';

Future<void> main() async {
  var chamadas = 0;
  final acesso = PrimeiroAcesso((nome, {params}) async {
    chamadas++;
    assert(nome == 'primeiro_acesso');
    assert(params!['p_nome'] == 'Rita');
    assert(params!['p_casa'] == 'Casa da Rita');
    assert(params!.length == 2);
    return {'id_utilizador': 21, 'id_habitacao': 35};
  });

  final ids = await acesso.iniciar(nome: ' Rita ', casa: 'Casa da Rita ');
  assert(ids.idUtilizador == 21 && ids.idHabitacao == 35);

  try {
    await acesso.iniciar(nome: 'Rita', casa: '  ');
    throw StateError('Aceitou uma habitação vazia');
  } on ArgumentError {
    assert(chamadas == 1);
  }
}

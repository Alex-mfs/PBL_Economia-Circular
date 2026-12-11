import '../lib/alertas_validade.dart';
import '../lib/utilizador.dart';

Future<void> main() async {
  final chamadas = <Map<String, dynamic>?>[];
  final alertas = AlertasValidade((nome, {params}) async {
    assert(nome == 'alimentos_a_expirar');
    chamadas.add(params);
    return [];
  });

  final utilizador = Utilizador(
    id: 1,
    alertasAtivos: false,
    antecedenciaAlertasDias: 3,
  );
  assert((await alertas.listarPara(utilizador, 2)).isEmpty);
  assert(chamadas.isEmpty);

  utilizador.configurarAlertas(ativos: true, dias: 0);
  await alertas.listarPara(utilizador, 2);
  assert(chamadas.single?['p_habitacao'] == 2);
  assert(chamadas.single?['p_dias'] == 0);

  try {
    utilizador.configurarAlertas(ativos: false, dias: -1);
    throw StateError('Aceitou uma antecedência negativa');
  } on ArgumentError {
    assert(utilizador.alertasAtivos && utilizador.antecedenciaAlertasDias == 0);
  }
}

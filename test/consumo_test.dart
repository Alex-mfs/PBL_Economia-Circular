import '../lib/despensa.dart';

void main() {
  AlimentoRegistado leite(int id) => AlimentoRegistado(
    id: id,
    idHabitacao: 1,
    nome: 'Leite',
    quantidade: 0.30,
    unidade: 'L',
    validade: DateTime(2027, 1, id),
    estado: 'disponivel',
  );

  var despensa = Despensa([leite(1), leite(2)]);
  void consumir(num quantidade, {int casa = 1}) {
    despensa = despensa.consumir(
      idHabitacao: casa,
      idAlimento: 2,
      idUtilizador: 7,
      quantidade: quantidade,
    );
  }

  consumir(0.10);
  assert(despensa.listar(1).last.quantidade == 0.20);
  assert(despensa.consumos.single.idUtilizador == 7);
  assert(despensa.consumos.single.idAlimento == 2);

  for (final valor in [0, -1, 0.001, 0.21, double.nan]) {
    try {
      consumir(valor);
      throw Exception('Consumo inválido aceite: $valor');
    } on ArgumentError {
      assert(despensa.consumos.length == 1);
    }
  }

  void verificarIndisponivel(int casa) {
    try {
      consumir(0.10, casa: casa);
      throw Exception('Consumo de lote indisponível');
    } on StateError {
      assert(despensa.listar(casa).every((a) => a.id != 2));
    }
  }

  verificarIndisponivel(2);
  consumir(0.20);
  assert(despensa.alimentos.last.estado == 'consumido');
  assert(despensa.listar(1).single.quantidade == 0.30);
  verificarIndisponivel(1);
  assert(despensa.consumos.length == 2);
}

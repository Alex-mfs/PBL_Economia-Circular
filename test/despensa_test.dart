import '../lib/despensa.dart';

/// Cria um lote para os exemplos de duas habitações.
AlimentoRegistado lote(int id, String nome, int dia,
    {int casa = 1, int quantidade = 1, String estado = 'disponivel'}) {
  return AlimentoRegistado(
    id: id,
    idHabitacao: casa,
    nome: nome,
    quantidade: quantidade,
    unidade: 'un.',
    validade: DateTime(2026, 12, dia),
    estado: estado,
  );
}

/// Verifica a ordem, os estados e a separação entre habitações.
void main() {
  final despensa = Despensa([
    lote(1, 'Leite', 9),
    lote(3, 'Ovos', 6),
    lote(2, 'Iogurte', 6),
    lote(4, 'Pão', 5, casa: 2),
    lote(5, 'Maçã', 4, estado: 'consumido'),
    lote(6, 'Queijo', 3, estado: 'descartado'),
    lote(7, 'Arroz', 2, quantidade: 0),
  ]);

  final casa = despensa.listar(1);
  assert(casa.map((a) => a.id).join(',') == '2,3,1');
  assert(despensa.listar(2).single.nome == 'Pão');
  assert(despensa.listar(99).isEmpty);
  assert(despensa.alimentos.first.id == 1);

  for (final alimento in casa) {
    print(alimento.nome);
  }
}

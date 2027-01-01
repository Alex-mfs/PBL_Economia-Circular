import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tanavalidade/despensa.dart';
import 'package:tanavalidade/main.dart';

void main() {
  test('Mantém lotes distintos e o histórico de consumo', () {
    final hoje = DateTime.now();
    final anterior = exemplo(
      hoje,
    ).consumir(idHabitacao: 1, idAlimento: 5, idUtilizador: 1, quantidade: 1);
    final nova = anterior.adicionar(
      idHabitacao: 1,
      nome: ' Leite ',
      quantidade: 2,
      unidade: 'L',
      validade: hoje,
    );
    final leites = nova.listar(1).where((lote) => lote.nome == 'Leite');
    expect(leites.map((lote) => lote.id), [7, 1]);
    expect(nova.consumos.single.idAlimento, 5);
    expect(nova.listar(2), isEmpty);
    expect(anterior.alimentos.length, 6);
  });

  testWidgets('Valida o lote, guarda e consome parte da quantidade', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 740));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const TaNaValidade(Despensa([])));
    await tester.pumpAndSettle();

    Future<void> tocar(String texto) async {
      await tester.tap(find.text(texto).first);
      await tester.pumpAndSettle();
    }

    await tocar('Fora de prazo');
    await tocar('Adicionar alimento');
    await tester.enterText(find.byType(TextField).last, '1,5');
    await tocar('Guardar');
    expect(find.text('Indica o alimento'), findsOneWidget);
    expect(find.text('Indica unidades inteiras'), findsOneWidget);
    expect(find.text('Escolhe a validade'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'Arroz');
    await tocar('kg');
    await tocar('Escolher validade');
    final calendario = tester.element(find.byType(DatePickerDialog));
    await tocar(MaterialLocalizations.of(calendario).okButtonLabel);
    await tocar('Guardar');
    expect(find.text('Arroz'), findsOneWidget);
    expect(find.text('Expira hoje'), findsOneWidget);
    await tocar('Consumir');
    await tester.enterText(find.byType(TextField), '0.25');
    await tocar('Confirmar');
    expect(find.textContaining('1,25 kg'), findsOneWidget);
    await tocar('Desfazer');
    expect(find.textContaining('1,5 kg'), findsOneWidget);
  });
}

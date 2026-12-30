import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tanavalidade/main.dart';
import 'package:tanavalidade/pagina_despensa.dart';

void main() {
  test('Conta dias de calendário mesmo na mudança de hora', () {
    expect(diasAte(DateTime(2026, 3, 30), DateTime(2026, 3, 29, 23)), 1);
  });

  testWidgets('Filtra, valida o consumo e permite desfazer', (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 740));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(TaNaValidade(exemplo(DateTime.now())));
    await tester.pumpAndSettle();

    Future<void> tocar(String texto) async {
      await tester.tap(find.text(texto).first);
      await tester.pumpAndSettle();
    }

    await tocar('Fora de prazo');
    expect(find.text('Queijo fresco'), findsOneWidget);
    expect(find.text('Consumir'), findsNothing);
    await tocar('Até 3 dias');
    expect(find.text('Leite'), findsOneWidget);
    expect(find.text('Tomate'), findsOneWidget);
    expect(find.text('Ovos'), findsNothing);

    await tester.tap(find.text('Consumir').at(1));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '2');
    await tocar('Confirmar');
    expect(find.text('Excede a quantidade disponível'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '0,25');
    await tocar('Confirmar');
    expect(find.textContaining('0,5 L'), findsOneWidget);
    await tocar('Desfazer');
    expect(find.textContaining('0,75 L'), findsOneWidget);

    await tocar('Consumir');
    await tocar('Confirmar');
    expect(find.text('Iogurte natural'), findsNothing);
  });

  testWidgets('Rejeita frações de unidades e permite cancelar', (tester) async {
    await tester.pumpWidget(TaNaValidade(exemplo(DateTime.now())));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Consumir').first);
    await tester.pumpAndSettle();
    expect(find.text('Consumir Iogurte natural'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '0,5');
    await tester.tap(find.text('Confirmar'));
    await tester.pumpAndSettle();
    expect(find.text('Indica unidades inteiras'), findsOneWidget);
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(find.textContaining('2 un.'), findsOneWidget);
    expect(find.text('Desfazer'), findsNothing);
  });
}

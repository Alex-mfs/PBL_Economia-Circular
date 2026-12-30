import 'package:material_ui/material_ui.dart';

import 'despensa.dart';
import 'pagina_despensa.dart';

void main() => runApp(TaNaValidade(exemplo(DateTime.now())));

class TaNaValidade extends StatelessWidget {
  final Despensa despensa;
  const TaNaValidade(this.despensa, {super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'TáNaValidade',
    locale: const Locale('pt', 'PT'),
    supportedLocales: const [Locale('pt', 'PT')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xff196047)),
      scaffoldBackgroundColor: const Color(0xfff6f7f2),
    ),
    home: PaginaDespensa(despensa, idHabitacao: 1, idUtilizador: 1),
  );
}

Despensa exemplo(DateTime hoje) {
  AlimentoRegistado lote(
    int id,
    String nome,
    num quantidade,
    String unidade,
    int dias,
  ) => AlimentoRegistado(
    id: id,
    nome: nome,
    idHabitacao: 1,
    quantidade: quantidade,
    unidade: unidade,
    estado: 'disponivel',
    validade: DateTime(hoje.year, hoje.month, hoje.day + dias),
  );

  return Despensa([
    lote(1, 'Leite', 0.75, 'L', 1),
    lote(2, 'Iogurte natural', 2, 'un.', 0),
    lote(3, 'Ovos', 6, 'un.', 8),
    lote(4, 'Tomate', 0.5, 'kg', 3),
    lote(5, 'Leite', 1, 'L', 6),
    lote(6, 'Queijo fresco', 1, 'un.', -1),
  ]);
}

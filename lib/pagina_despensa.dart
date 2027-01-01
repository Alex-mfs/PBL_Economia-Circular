import 'package:material_ui/material_ui.dart';

import 'consumo_dialog.dart';
import 'despensa.dart';
import 'novo_alimento.dart';
import 'quantidade.dart';

enum Filtro { todos, proximos, expirados }

int diasAte(DateTime validade, DateTime hoje) {
  DateTime dia(DateTime d) => DateTime.utc(d.year, d.month, d.day);
  return dia(validade).difference(dia(hoje)).inDays;
}

class PaginaDespensa extends StatefulWidget {
  final Despensa inicial;
  final int idHabitacao;
  final int idUtilizador;

  const PaginaDespensa(
    this.inicial, {
    required this.idHabitacao,
    required this.idUtilizador,
    super.key,
  });

  @override
  State<PaginaDespensa> createState() => _PaginaDespensaState();
}

class _PaginaDespensaState extends State<PaginaDespensa> {
  late Despensa despensa = widget.inicial;
  Filtro filtro = Filtro.todos;

  Future<void> adicionar() async {
    final lote = await Navigator.push<NovoLote>(
      context,
      MaterialPageRoute(builder: (_) => const NovoAlimento()),
    );
    if (!mounted || lote == null) return;
    setState(() {
      despensa = despensa.adicionar(
        idHabitacao: widget.idHabitacao,
        nome: lote.nome,
        quantidade: lote.quantidade,
        unidade: lote.unidade,
        validade: lote.validade,
      );
      filtro = Filtro.todos;
    });
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text('${lote.nome} na despensa')));
  }

  Future<void> consumir(AlimentoRegistado lote) async {
    final quantidade = await pedirConsumo(context, lote);
    if (!mounted || quantidade == null) return;
    final anterior = despensa;
    final atualizada = anterior.consumir(
      idHabitacao: widget.idHabitacao,
      idUtilizador: widget.idUtilizador,
      idAlimento: lote.id,
      quantidade: quantidade,
    );
    setState(() => despensa = atualizada);
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(
            '${lote.nome} · ${quantidadePt(quantidade)} ${lote.unidade} consumidos',
          ),
          action: SnackBarAction(
            label: 'Desfazer',
            onPressed: () {
              if (mounted && despensa == atualizada)
                setState(() => despensa = anterior);
            },
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final hoje = DateTime.now();
    final lotes = despensa.listar(widget.idHabitacao).where((lote) {
      final dias = diasAte(lote.validade, hoje);
      return switch (filtro) {
        Filtro.todos => true,
        Filtro.proximos => dias >= 0 && dias <= 3,
        Filtro.expirados => dias < 0,
      };
    }).toList();

    return Scaffold(
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                const Text(
                  'TáNaValidade  ·  Demonstração',
                  style: TextStyle(
                    color: Color(0xff196047),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'A minha despensa',
                  style: Theme.of(context).textTheme.headlineMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                Align(
                  alignment: Alignment.centerLeft,
                  child: FilledButton.icon(
                    onPressed: adicionar,
                    icon: const Icon(Icons.add),
                    label: const Text('Adicionar alimento'),
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final item in Filtro.values)
                      ChoiceChip(
                        label: Text(switch (item) {
                          Filtro.todos => 'Todos',
                          Filtro.proximos => 'Até 3 dias',
                          Filtro.expirados => 'Fora de prazo',
                        }),
                        showCheckmark: false,
                        selected: filtro == item,
                        onSelected: (_) => setState(() => filtro = item),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                if (lotes.isEmpty) const Text('Sem alimentos nesta lista.'),
                for (final lote in lotes)
                  linha(lote, diasAte(lote.validade, hoje)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget linha(AlimentoRegistado lote, int dias) {
    final data = MaterialLocalizations.of(context)
        .formatShortDate(lote.validade);
    final prazo = switch (dias) {
      < 0 => 'Fora de prazo',
      0 => 'Expira hoje',
      1 => 'Expira amanhã',
      _ => 'Expira em $dias dias',
    };
    return Card(
      elevation: 0,
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(lote.nome, style: Theme.of(context).textTheme.titleMedium),
            Text('${quantidadePt(lote.quantidade)} ${lote.unidade}  ·  $data'),
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 16,
              children: [
                Text(
                  prazo,
                  style: TextStyle(
                    color: dias < 0
                        ? Colors.red.shade800
                        : dias <= 3
                        ? Colors.brown.shade700
                        : Colors.teal.shade800,
                  ),
                ),
                if (dias >= 0)
                  TextButton(
                    onPressed: () => consumir(lote),
                    child: const Text('Consumir'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

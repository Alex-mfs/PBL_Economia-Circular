import 'package:material_ui/material_ui.dart';
import 'despensa.dart';

String quantidadePt(num valor) => valor
    .toStringAsFixed(2)
    .replaceFirst(RegExp(r'\.?0+$'), '')
    .replaceFirst('.', ',');

Future<num?> pedirConsumo(BuildContext context, AlimentoRegistado lote) {
  final disponivel = quantidadePt(lote.quantidade);
  final form = GlobalKey<FormState>();
  num? valor;
  void confirmar() {
    if (form.currentState!.validate())
      Navigator.of(form.currentContext!).pop(valor);
  }

  return showDialog<num>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text('Consumir ${lote.nome}'),
      content: SingleChildScrollView(
        child: Form(
          key: form,
          child: TextFormField(
            autofocus: true,
            initialValue: disponivel,
            decoration: InputDecoration(
              labelText: 'Quantidade',
              suffixText: lote.unidade,
              helperText: 'Disponível: $disponivel ${lote.unidade}',
            ),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onFieldSubmitted: (_) => confirmar(),
            validator: (texto) {
              final entrada = (texto ?? '').trim().replaceAll(',', '.');
              if (!RegExp(r'^\d+(\.\d{1,2})?$').hasMatch(entrada)) {
                return 'Usa até duas casas decimais';
              }
              final q = num.parse(entrada);
              if (q <= 0) return 'Indica uma quantidade positiva';
              if (q > lote.quantidade) return 'Excede a quantidade disponível';
              if (lote.unidade == 'un.' && q != q.round())
                return 'Indica unidades inteiras';
              valor = q;
              return null;
            },
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton(onPressed: confirmar, child: const Text('Confirmar')),
      ],
    ),
  );
}

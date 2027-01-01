import 'package:material_ui/material_ui.dart';

import 'despensa.dart';
import 'quantidade.dart';

Future<num?> pedirConsumo(BuildContext context, AlimentoRegistado lote) {
  final disponivel = quantidadePt(lote.quantidade);
  final form = GlobalKey<FormState>();
  num? valor;
  void confirmar() {
    if (!form.currentState!.validate()) return;
    form.currentState!.save();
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
            validator: (texto) => validarQuantidade(
              texto,
              lote.unidade,
              disponivel: lote.quantidade,
            ),
            onSaved: (texto) => valor = lerQuantidade(texto!),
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

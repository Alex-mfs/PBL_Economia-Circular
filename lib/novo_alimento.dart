import 'package:material_ui/material_ui.dart';

import 'quantidade.dart';

typedef NovoLote = ({
  String nome,
  num quantidade,
  String unidade,
  DateTime validade,
});

class NovoAlimento extends StatefulWidget {
  const NovoAlimento({super.key});

  @override
  State<NovoAlimento> createState() => _NovoAlimentoState();
}

class _NovoAlimentoState extends State<NovoAlimento> {
  final form = GlobalKey<FormState>();
  String nome = '';
  String unidade = 'un.';
  num quantidade = 0;
  DateTime? validade;

  void guardar() {
    if (!form.currentState!.validate()) return;
    form.currentState!.save();
    Navigator.pop<NovoLote>(context, (
      nome: nome,
      quantidade: quantidade,
      unidade: unidade,
      validade: validade!,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Adicionar alimento')),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Form(
              key: form,
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  TextFormField(
                    decoration: const InputDecoration(
                      labelText: 'Alimento',
                      hintText: 'Ex. Maçã',
                    ),
                    textCapitalization: TextCapitalization.sentences,
                    textInputAction: TextInputAction.next,
                    validator: (v) =>
                        (v ?? '').trim().isEmpty ? 'Indica o alimento' : null,
                    onSaved: (v) => nome = v!.trim(),
                  ),
                  const SizedBox(height: 16),
                  const Text('Unidade'),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final u in ['un.', 'kg', 'g', 'L', 'ml'])
                        ChoiceChip(
                          label: Text(u),
                          showCheckmark: false,
                          selected: unidade == u,
                          onSelected: (_) => setState(() => unidade = u),
                        ),
                    ],
                  ),
                  TextFormField(
                    decoration: InputDecoration(
                      labelText: 'Quantidade',
                      suffixText: unidade,
                    ),
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    validator: (v) => validarQuantidade(v, unidade),
                    onSaved: (v) => quantidade = lerQuantidade(v!),
                  ),
                  const SizedBox(height: 20),
                  FormField<DateTime>(
                    validator: (v) => v == null ? 'Escolhe a validade' : null,
                    onSaved: (v) => validade = v,
                    builder: (campo) => Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        OutlinedButton.icon(
                          icon: const Icon(Icons.calendar_today_outlined),
                          label: Text(
                            campo.value == null
                                ? 'Escolher validade'
                                : MaterialLocalizations.of(context)
                                      .formatShortDate(campo.value!),
                          ),
                          onPressed: () async {
                            final hoje = DateTime.now();
                            final data = await showDatePicker(
                              context: context,
                              initialDate: campo.value ?? hoje,
                              firstDate: hoje,
                              lastDate: DateTime(hoje.year + 20, 12, 31),
                            );
                            if (campo.mounted && data != null)
                              campo.didChange(data);
                          },
                        ),
                        if (campo.hasError)
                          Text(
                            campo.errorText!,
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.error,
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: guardar,
                    child: const Text('Guardar'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

String quantidadePt(num valor) => valor
    .toStringAsFixed(2)
    .replaceFirst(RegExp(r'\.?0+$'), '')
    .replaceFirst('.', ',');

num lerQuantidade(String texto) => num.parse(texto.trim().replaceAll(',', '.'));

String? validarQuantidade(String? texto, String unidade, {num? disponivel}) {
  final entrada = texto?.trim() ?? '';
  if (entrada.isEmpty) return 'Indica a quantidade';
  if (!RegExp(r'^\d+([.,]\d{1,2})?$').hasMatch(entrada)) {
    return 'Usa até duas casas decimais';
  }
  final valor = lerQuantidade(entrada);
  if (valor <= 0) return 'Indica uma quantidade positiva';
  if (disponivel != null && valor > disponivel) {
    return 'Excede a quantidade disponível';
  }
  if (valor > 99999999.99) return 'Quantidade demasiado elevada';
  if (unidade == 'un.' && valor != valor.round()) {
    return 'Indica unidades inteiras';
  }
  return null;
}

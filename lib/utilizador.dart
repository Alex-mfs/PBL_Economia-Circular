class Utilizador {
  final int id;
  bool _alertasAtivos;
  int _antecedenciaAlertasDias;

  Utilizador({
    required this.id,
    required bool alertasAtivos,
    required int antecedenciaAlertasDias,
  }) : _alertasAtivos = alertasAtivos,
       _antecedenciaAlertasDias = _validarDias(antecedenciaAlertasDias);

  bool get alertasAtivos => _alertasAtivos;
  int get antecedenciaAlertasDias => _antecedenciaAlertasDias;

  void configurarAlertas({required bool ativos, required int dias}) {
    _antecedenciaAlertasDias = _validarDias(dias);
    _alertasAtivos = ativos;
  }

  static int _validarDias(int dias) {
    if (dias < 0) throw ArgumentError.value(dias, 'dias');
    return dias;
  }
}

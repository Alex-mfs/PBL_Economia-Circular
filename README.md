# PBL_Economia-Circular
Project Based Learning IADE 3 semestre

## TáNaValidade em Flutter

Com o Flutter instalado (testado na versão 3.50.4), corre na raiz do projeto:

```sh
flutter pub get
flutter run -d chrome
```

A despensa abre com dados de exemplo. Em **Até 3 dias**, escolhe o leite e consome
**0,25 L**. A quantidade passa de 0,75 L para 0,5 L. Usa **Desfazer** para repor o lote.

Em **Adicionar alimento**, guarda um novo lote com nome, unidade, quantidade e validade.
Podes registar o mesmo produto com validades diferentes e consumir cada lote em separado.

Os dados ficam em memória e voltam ao estado inicial ao recarregar a página.
Esta demonstração funciona sem ligação ao Supabase.

### Testes

```sh
dart --enable-asserts test/despensa_test.dart
dart --enable-asserts test/consumo_test.dart
flutter test test/pagina_despensa_test.dart test/novo_alimento_test.dart
```

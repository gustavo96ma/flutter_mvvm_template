## Gerador de template Flutter (MVVM)

Este script cria um projeto Flutter "Empty" e monta uma estrutura de pastas baseada em MVVM, além de adicionar as dependências básicas via `flutter pub add`.

Pré-requisitos
- Flutter SDK instalado e disponível no PATH (`flutter`).
- Dart SDK (vem com o Flutter).

Uso
1. A partir da raiz deste pacote execute:

```bash
dart run bin/flutter_mvvm_template.dart nome_do_app
```

Ou forneça um diretório alvo:

```bash
dart run bin/flutter_mvvm_template.dart nome_do_app ./apps
```

O que o gerador faz
- Executa `flutter create <target>` para criar o projeto Flutter.
- Adiciona pacotes via `flutter pub add` (as versões são resolvidas automaticamente):
  - provider
  - result_command
- Cria pastas com base em um único arquivo JSON localizado em `templates/structure.json` (se existir). O JSON pode ser:

- Um array de paths relativos:

```json
[
  "lib/viewmodels",
  "lib/views",
  "lib/models"
]
```

- Ou um objeto com a chave `folders`:

```json
{
  "folders": ["lib/viewmodels", "lib/views", "lib/models"]
}
```

- Para cada pasta listada o gerador cria o diretório e adiciona um arquivo `.gitkeep` vazio dentro, garantindo que a pasta seja rastreável no Git.
- Se `templates/structure.json` estiver ausente ou vazia, o gerador usa um conjunto MVVM padrão:

  - lib/viewmodels
  - lib/views
  - lib/models
  - lib/services
  - lib/widgets

- Observação: removemos os arquivos `.dart` de template da pasta `templates/` — agora o único arquivo de template esperado é `structure.json`.

Pós-criação
- O gerador também executa `flutter pub get`/`flutter pub add` de forma tentativa; se ocorrerem erros de dependência, abra o projeto gerado e rode `flutter pub get` para resolver.

Exemplo rápido

```bash
dart run bin/flutter_mvvm_template.dart minha_app
cd minha_app
flutter run
```

Como customizar
- Edite `templates/structure.json` para mudar a estrutura de pastas que será criada.

Formato recomendado (exemplo completo):

```json
{
  "folders": [
    "lib/viewmodels",
    "lib/views",
    "lib/models",
    "lib/services",
    "lib/widgets",
    "assets/images",
    "test"
  ]
}
```

Isso criará também `assets/images` e `test` com `.gitkeep` dentro.

Erros comuns / solução
- Se `flutter` não estiver no PATH, instale o Flutter e certifique-se de que o comando `flutter` funciona no terminal.
- Se `flutter pub add` falhar por conflitos, abra o projeto gerado, ajuste `pubspec.yaml` e rode `flutter pub get`.

Licença
Este gerador é MIT/AS-IS. Use e modifique à vontade.

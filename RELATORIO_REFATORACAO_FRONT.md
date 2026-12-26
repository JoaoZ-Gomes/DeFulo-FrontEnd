# Relatório da refatoração do front

Dezembro de 2026, branch `refactor/padronizacao-front`. O app é Flutter; os
itens do pedido escritos para React foram adaptados.

## Padrão aplicado

- **Estado:** Riverpod, como já era. Uma tela ou componente por arquivo.
- **Pastas:** `core/` (banco, sync, sessão, tema), `features/<área>/` com
  `model`, `providers`, `screens` e `widgets`, e `shared/` para o que é comum.
- **Visual:** cores, espaços e raios só por `core/theme/app_tokens.dart`; temas
  claro e escuro montados com os mesmos componentes em `app_theme.dart`.
- **Componentes:** cards, campos, botão de salvar, selos, listas, formulário,
  diálogos e os estados de carregando, vazio e erro ficam em `shared/`, uma vez só.
- **Erros:** a pessoa vê uma mensagem simples, com "Tentar novamente" quando
  cabe; a causa técnica vai para o log.
- **Lint:** modo estrito do Dart, ordem de imports e aspas verificadas. O CI
  reprova formatação, erros e avisos.

## O que foi corrigido

### Crítico
- Responsável, quantidade e status do evento se perdiam na sincronização. A API
  passou a guardar os três, como campos opcionais.
- O horário do evento aparecia 3 horas adiantado depois de sincronizar.
- Salvar logo ao abrir o app falhava, porque o formulário não esperava o banco.

### Alto
- O detalhe de fazenda e talhão ficava com dados antigos depois de editar.
- Formulários aceitavam valores que o servidor recusa. Agora usam os mesmos limites.
- O modo escuro tinha textos ilegíveis em 14 telas; o claro, em 10.
- Ícones de voltar e excluir invisíveis sobre a barra do topo.
- "1.250" era lido como 1,25 hectare.
- Botões e campos cortados em telas de 360 px e com letra grande.

### Médio
- 25 botões sem nome para leitor de tela e 6 menores que o toque mínimo.
- A exclusão de fazenda só existia com toque longo; agora está em um menu.
- Leitura ausente de umidade ou temperatura aparece como "Sem leitura".
- Textos do sistema (calendário, seleção) em português.
- Navegação lateral e larguras limitadas em telas grandes.
- Tema passou a funcionar: automático, claro ou escuro, e fica gravado.

### Baixo
- Removidos código, documentos e pacotes sem uso.
- Nome, descrição e cor do app corrigidos no Android, no iOS e na web.
- Botões sem função foram escondidos até existirem: "Esqueceu a senha?",
  "Registre-se", GPS e foto do laudo, editar perfil, idioma, notificações e segurança.

## Antes e depois

| Medida | Antes | Depois |
|---|---|---|
| Falhas de contraste (claro / escuro) | 28 / 61 | 0 / 0 |
| Botões sem nome | 25 | 0 |
| Áreas de toque pequenas | 6 | 0 |
| Testes | 40 | 121 |
| Erros e avisos do analisador | havia avisos | 0 |

Os testes de tela abrem cada tela com e sem dados, nos dois temas, em 360 e
1440 px e com letra 1,5 vez maior.

## Pendências

- **`package:flutter/material.dart` obsoleto:** o Flutter pede o pacote novo
  `material_ui`. São mensagens informativas, não reprovam o CI. Depende de aprovar o pacote.
- **Capina:** o servidor não conhece esse tipo e recusa o evento.
- **Tipo do evento editado:** a API de edição não recebe tipo nem data, então a
  mudança fica só no aparelho.
- **Localização da fazenda:** o servidor não guarda, então some em outro aparelho.
- **Conflitos de edição:** três `TODO` em `sync_engine.dart` dependem de
  endpoints que ainda não existem no servidor.
- **Web:** o app não compila para web por causa do banco local. Só os metadados
  foram ajustados.

## Riscos

- As telas foram conferidas por testes e imagens geradas, não em um celular real.
- Sem `API_BASE_URL` no build, o app aponta para `localhost`.

## Checklist de produção

- [x] `.env.example` com a URL da API por ambiente, sem segredos
- [x] Sessão expirada, recusa do servidor e falta de internet com mensagem própria
- [x] Nome, descrição e ícone
- [x] Build de release verificado no CI
- [ ] Endereço definitivo do servidor em `.env.prod`
- [ ] Chave de assinatura de release (hoje é a de debug)
- [ ] Teste em um celular real
- [ ] Aumentar `version` no `pubspec.yaml` a cada publicação

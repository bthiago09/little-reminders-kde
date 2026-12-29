# Contributing

🇧🇷 [Versão em português](#português-brasil)

Thanks for helping! This is a small QML + JavaScript plasmoid with no build step.

## Project layout
```
metadata.json               Plugin id, name, version, license
contents/
├── config/
│   ├── main.xml            Settings schema (kcfg) and internal state entries
│   └── config.qml          Pages of the settings dialog
├── ui/
│   ├── main.qml            All logic: timers, history, notifications, persistence
│   ├── ReminderChip.qml    One reminder in the panel (display + clicks only)
│   ├── PopupView.qml       The popup: reminder rows + glass counter
│   ├── ReminderRow.qml     One reminder in the popup (display + signals only)
│   ├── PopupButton.qml     The only button used in the popup
│   ├── Metrics.qml         Every size used in the popup (singleton, see qmldir)
│   ├── StatsView.qml       The popup's statistics page
│   ├── WeekChart.qml       One 7-day bar chart
│   ├── LockWatcher.qml     Is the screen locked? (D-Bus)
│   ├── FullscreenWatcher.qml  Is a fullscreen window visible?
│   ├── DndWatcher.qml      Is Do Not Disturb on? (D-Bus)
│   ├── configGeneral.qml   The "General" settings page
│   ├── strings.js          All user-visible text, per language
│   ├── stats.js            Daily history: counts, averages, streak
│   └── timefmt.js          Rounding/formatting of remaining time
└── icons/                  Monochrome SVGs, recolored by the theme
```

Only `main.qml` changes state. The other components receive data through properties and report clicks through signals (or by calling `app.<action>` in `PopupView`).

**How the timers work:** each reminder stores the moment it is due (`dueAt`, ms since epoch). Nothing counts down; the remaining time is always `dueAt - now`, so suspend and restarts can't skew it. The state is saved as JSON in the `State` group of the config (`waterState`, `standState`, `historyState`).

**Done vs. reset:** `markDone()` is the user confirming (and it counts a glass for water). `reset()` is the internal restart, used for interval changes and time away (suspend or locked screen), and it counts nothing.

## Development loop
```bash
kpackagetool6 -t Plasma/Applet -i .        # first install
kpackagetool6 -t Plasma/Applet -u .        # after each change
plasmawindowed com.thigas.littlereminders  # run it in a window; QML errors go to the terminal
systemctl --user restart plasma-plasmashell  # reload the copy in your panel
```
To test the "overdue" state without waiting, set a 1-minute interval in the settings. `plasmawindowed` always shows the panel view; to see the popup, add the widget to a panel.

## Text and languages
- Never hard-code user-visible text in QML. Add a key to **both** `en` and `pt_BR` in `contents/ui/strings.js` and use `tr("key")`.
- To add a language, copy the `en` block, translate it, and add the locale code to `languages` and `nativeNames`.
- `metadata.json` holds the name and description shown in Plasma's widget picker (`Name[xx]`, `Description[xx]`).

## Code comments
Good names come first: a clear name removes the need for most comments. When you do comment:

**Do comment**
- **Why, not what.** Explain intent, decisions and exceptions that the code itself can't show.
- **Non-obvious decisions, workarounds and API limits.** Examples here: suspend is detected through the gap between timer ticks, and `onIntervalMinChanged` also fires at startup, when the config value replaces the default.
- **Public contracts of reusable components.** Write one short `//` line above each public `property` and `signal`, plus a summary at the top of the file. See `ReminderChip.qml`.
- **Tracked TODOs**, written with context: `// TODO(v2): ...` or `// TODO(#12): ...`.

**Don't**
- Don't restate the code line by line.
- Don't leave commented-out code. Git keeps the history.
- Don't put author names, dates or changelogs in files. Authors go in `metadata.json` and the license goes in `LICENSE`.
- Don't write long architecture essays in code. Put them in the README or in this file.

**Format**
- Write comments and identifiers in **English**.
- Put the comment on the line above the code. A short trailing comment is fine only to note a unit or value in a list of properties.
- Use `//` in QML/JS and `<!-- -->` in XML.
- Section separators (`// ---- Clock ----`) are fine in long files (over about 150 lines) to help navigation.
- **Update comments together with the code.** A stale comment is worse than none, so reviewers should check it.

## Commits
- Keep commits small and focused. Write messages in English, in the imperative mood (e.g. "Add snooze button to popup").
- Before committing, test in `plasmawindowed` and make sure the terminal shows no QML warnings.

---

## Português (Brasil)

Obrigado por ajudar! Este é um plasmoid pequeno em QML + JavaScript, sem etapa de build.

### Estrutura do projeto
```
metadata.json               Id do plugin, nome, versão, licença
contents/
├── config/
│   ├── main.xml            Esquema das configurações (kcfg) e entradas de estado interno
│   └── config.qml          Páginas da janela de configurações
├── ui/
│   ├── main.qml            Toda a lógica: timers, histórico, notificações, persistência
│   ├── ReminderChip.qml    Um lembrete no painel (só exibição + cliques)
│   ├── PopupView.qml       O popup: linhas dos lembretes + contador de copos
│   ├── ReminderRow.qml     Um lembrete no popup (só exibição + sinais)
│   ├── PopupButton.qml     O único botão usado no popup
│   ├── Metrics.qml         Todas as medidas do popup (singleton, veja o qmldir)
│   ├── StatsView.qml       A página de estatísticas do popup
│   ├── WeekChart.qml       Um gráfico de barras de 7 dias
│   ├── LockWatcher.qml     A tela está bloqueada? (D-Bus)
│   ├── FullscreenWatcher.qml  Há uma janela em tela cheia visível?
│   ├── DndWatcher.qml      O "Não perturbe" está ligado? (D-Bus)
│   ├── configGeneral.qml   A página "Geral" das configurações
│   ├── strings.js          Todo texto visível ao usuário, por idioma
│   ├── stats.js            Histórico diário: contagens, médias, sequência
│   └── timefmt.js          Arredondamento/formatação do tempo restante
└── icons/                  SVGs monocromáticos, recoloridos pelo tema
```

Só o `main.qml` muda o estado. Os outros componentes recebem dados por propriedades e avisam dos cliques por sinais (ou, no `PopupView`, chamando `app.<ação>`).

**Como os timers funcionam:** cada lembrete guarda o momento em que vence (`dueAt`, em ms desde a epoch). Nada é decrementado; o tempo restante é sempre `dueAt - agora`, então suspensões e reinícios não bagunçam a contagem. O estado é salvo em JSON no grupo `State` da configuração (`waterState`, `standState`, `historyState`).

**Feito vs. reset:** `markDone()` é o usuário confirmando (e, na água, soma um copo). `reset()` é o reinício interno, usado quando o intervalo muda e nas ausências (suspensão ou tela bloqueada), e não conta nada.

### Ciclo de desenvolvimento
```bash
kpackagetool6 -t Plasma/Applet -i .        # primeira instalação
kpackagetool6 -t Plasma/Applet -u .        # depois de cada mudança
plasmawindowed com.thigas.littlereminders  # roda numa janela; erros de QML aparecem no terminal
systemctl --user restart plasma-plasmashell  # recarrega a cópia do painel
```
Para testar o estado "vencido" sem esperar, coloque um intervalo de 1 minuto nas configurações. O `plasmawindowed` sempre mostra a visão do painel; para ver o popup, adicione o widget a um painel.

### Textos e idiomas
- Nunca escreva texto visível ao usuário direto no QML. Adicione uma chave em **ambos** os blocos `en` e `pt_BR` de `contents/ui/strings.js` e use `tr("chave")`.
- Para adicionar um idioma, copie o bloco `en`, traduza e acrescente o código em `languages` e `nativeNames`.
- O `metadata.json` guarda o nome e a descrição exibidos no seletor de widgets do Plasma (`Name[xx]`, `Description[xx]`).

### Comentários no código
Nomes bons vêm primeiro: um nome claro dispensa a maioria dos comentários. Quando for comentar:

**Comente**
- **O porquê, não o quê.** Explique intenções, decisões e exceções que o próprio código não mostra.
- **Decisões não óbvias, workarounds e limites de API.** Exemplos aqui: a suspensão é detectada pelo intervalo entre os ticks do timer, e o `onIntervalMinChanged` também dispara na inicialização, quando o valor configurado substitui o padrão.
- **Contratos públicos de componentes reutilizáveis.** Escreva uma linha `//` curta acima de cada `property` e `signal` pública, mais um resumo no topo do arquivo. Veja o `ReminderChip.qml`.
- **TODOs rastreáveis**, escritos com contexto: `// TODO(v2): ...` ou `// TODO(#12): ...`.

**Não faça**
- Não repita o código linha a linha.
- Não deixe código comentado. O Git guarda o histórico.
- Não coloque autoria, datas ou changelog nos arquivos. Os autores ficam no `metadata.json` e a licença no `LICENSE`.
- Não escreva "testamentos" de arquitetura no código. Coloque no README ou neste arquivo.

**Formato**
- Escreva comentários e identificadores em **inglês**.
- Coloque o comentário na linha de cima do código. Um comentário curto no fim da linha só vale para anotar uma unidade ou um valor numa lista de propriedades.
- Use `//` em QML/JS e `<!-- -->` em XML.
- Separadores de seção (`// ---- Clock ----`) são aceitos em arquivos longos (mais de umas 150 linhas) para ajudar a navegar.
- **Atualize os comentários junto com o código.** Um comentário desatualizado é pior que nenhum, então quem revisa deve conferir.

### Commits
- Faça commits pequenos e focados. Escreva as mensagens em inglês, no imperativo (ex.: "Add snooze button to popup").
- Antes de commitar, teste no `plasmawindowed` e confira que o terminal não mostra avisos de QML.

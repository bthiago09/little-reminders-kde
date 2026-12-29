# Little Reminders

🇧🇷 [Versão em português](#português-brasil)

A KDE Plasma 6 widget that reminds you to **drink water** 💧 and **stand up** 🧍.

It sits in your panel as two small countdowns. When one runs out you get a notification, and the icon turns red until you confirm you did it.

## Features
- Two independent timers, shown in whole minutes. The countdown switches to `m:ss` only during the last minute, so it doesn't catch your eye.
- A popup with *Drank* / *Stood up*, *snooze* and *pause* for each reminder.
- A daily glass counter, with an optional goal and progress bar. It resets at midnight.
- Notifications with **Done** and **Snooze** buttons.
- When both reminders are due within a few minutes of each other, you get **one** alert instead of two.
- An overdue reminder **doesn't restart by itself**: the next cycle begins only when you confirm.
- Locking the screen or suspending the PC for a while restarts the *stand up* timer, since you've obviously left the desk. If water is due when you're back, you get the alert then, without counting the time away as overdue.
- Ignored alerts **insist**: they repeat every minute, with a sound, until you confirm, snooze or pause.
- No alerts while the screen is locked. Over a fullscreen app they wait up to 5 minutes, then show anyway. A *Do Not Disturb* you turned on yourself is respected.
- Statistics for the last 7 days: glasses, stand-ups, averages and your goal streak.
- Timers survive Plasma restarts and reboots.
- English and Brazilian Portuguese, selectable in the settings.

## Usage
| Action | Result |
|---|---|
| Left click on a reminder | Open the popup |
| Left click on a **red** (overdue) reminder | Done: restart its timer |
| Middle click on a reminder | Pause / resume |
| **Done** / **Snooze** in the notification | Restart / postpone that timer (both, if the alert was merged) |
| Hover | Tooltip with the next due times and today's glasses |

Each *Drank* (in the popup, on the red icon or in the notification) adds one glass. Use **−/+** in the popup to fix the count, and the chart button next to it to see the statistics, where **−/+** next to *Stand up* fixes today's count. Neither touches the timers. Only what you confirm is counted.

**Settings** (right click → *Configure Little Reminders…*):

| Setting | Default |
|---|---|
| Language (Automatic / English / Português) | Automatic |
| Water interval | 45 min |
| Stand-up interval | 50 min |
| Snooze for | 5 min |
| Merge alerts due within (0 = never) | 5 min |
| Daily glass goal | on, 8 glasses |
| Always show seconds (`mm:ss`) | off |
| Repeat while overdue every (0 = alert once) | 1 min |
| Sound (never / only when repeating or late / always) | when repeating or late |
| Hold alerts while an app is fullscreen | on, at most 5 min (0 = until it ends) |
| Locked or suspended time that resets *stand up* | 5 min |

The *Automatic* language follows the system's interface language, and falls back to English if it's anything other than Portuguese.

## Install
Requires KDE Plasma 6. Nothing to compile.

```bash
git clone https://github.com/bthiago09/little-reminders-kde.git
cd little-reminders-kde
kpackagetool6 -t Plasma/Applet -i .
```

Then right click the panel → *Add Widgets…* → **Little Reminders**.

To update after pulling changes, run `kpackagetool6 -t Plasma/Applet -u .` and then `systemctl --user restart plasma-plasmashell`.

To uninstall, run `kpackagetool6 -t Plasma/Applet -r com.thigas.littlereminders`.

## Roadmap
- ~~**v2:** popup, snooze, merged alerts and a daily glass counter.~~ ✅
- ~~**v3:** no alerts over fullscreen apps, away detection by screen lock, and statistics.~~ ✅

## Contributing
See [CONTRIBUTING.md](CONTRIBUTING.md).

## License
[GPL-2.0-or-later](LICENSE)

---

## Português (Brasil)

Widget para o KDE Plasma 6 que lembra você de **tomar água** 💧 e **levantar** 🧍.

Ele fica no painel como duas contagens regressivas pequenas. Quando uma acaba, chega uma notificação, e o ícone fica vermelho até você confirmar que fez.

### Recursos
- Dois timers independentes, mostrados em minutos inteiros. A contagem só passa para `m:ss` no último minuto, para não chamar atenção.
- Um popup com *Bebi* / *Levantei*, *adiar* e *pausar* para cada lembrete.
- Um contador de copos do dia, com meta opcional e barra de progresso. Ele zera à meia-noite.
- Notificações com os botões **Feito** e **Adiar**.
- Quando os dois lembretes vencem com poucos minutos de diferença, chega **um** aviso só, em vez de dois.
- Um lembrete vencido **não reinicia sozinho**: o próximo ciclo só começa quando você confirma.
- Bloquear a tela ou suspender o PC por um tempo reinicia o timer de *levantar*, já que você obviamente saiu da mesa. Se a água estiver vencida quando você voltar, o aviso chega na hora, sem contar o tempo fora como atraso.
- Avisos ignorados **insistem**: repetem a cada minuto, com som, até você confirmar, adiar ou pausar.
- Nenhum aviso com a tela bloqueada. Em tela cheia eles esperam até 5 minutos e depois aparecem mesmo assim. Um *Não perturbe* que você mesmo ligou é respeitado.
- Estatísticas dos últimos 7 dias: copos, vezes que levantou, médias e dias seguidos na meta.
- Os timers continuam depois de reiniciar o Plasma ou o PC.
- Inglês e português do Brasil, escolhidos nas configurações.

### Uso
| Ação | Resultado |
|---|---|
| Clique esquerdo num lembrete | Abre o popup |
| Clique esquerdo num lembrete **vermelho** (vencido) | Feito: reinicia o timer |
| Clique do meio num lembrete | Pausa / retoma |
| **Feito** / **Adiar** na notificação | Reinicia / adia aquele timer (os dois, se o aviso foi agrupado) |
| Passar o mouse | Tooltip com os próximos horários e os copos do dia |

Cada *Bebi* (no popup, no ícone vermelho ou na notificação) soma um copo. Use o **−/+** do popup para corrigir a contagem e o botão de gráfico ao lado para ver as estatísticas, onde o **−/+** ao lado de *Levantar* corrige a contagem de hoje. Nenhum dos dois mexe nos timers. Só conta o que você confirma.

**Configurações** (botão direito → *Configurar Little Reminders…*):

| Opção | Padrão |
|---|---|
| Idioma (Automático / English / Português) | Automático |
| Intervalo da água | 45 min |
| Intervalo para levantar | 50 min |
| Adiar por | 5 min |
| Agrupar avisos com até (0 = nunca) | 5 min |
| Meta diária de copos | ligada, 8 copos |
| Sempre mostrar segundos (`mm:ss`) | desligado |
| Repetir enquanto vencido a cada (0 = avisar uma vez) | 1 min |
| Som (nunca / só ao repetir ou com atraso / sempre) | ao repetir ou com atraso |
| Segurar avisos com app em tela cheia | ligado, no máximo 5 min (0 = até sair) |
| Tempo de bloqueio ou suspensão que zera o *levantar* | 5 min |

O idioma *Automático* segue o idioma da interface do sistema e usa inglês quando ele não é português.

### Instalação
Precisa do KDE Plasma 6. Não há nada para compilar.

```bash
git clone https://github.com/bthiago09/little-reminders-kde.git
cd little-reminders-kde
kpackagetool6 -t Plasma/Applet -i .
```

Depois clique com o botão direito no painel → *Adicionar widgets…* → **Little Reminders**.

Para atualizar depois de baixar mudanças, rode `kpackagetool6 -t Plasma/Applet -u .` e depois `systemctl --user restart plasma-plasmashell`.

Para desinstalar, rode `kpackagetool6 -t Plasma/Applet -r com.thigas.littlereminders`.

### Próximas versões
- ~~**v2:** popup, adiar, avisos agrupados e contador de copos do dia.~~ ✅
- ~~**v3:** sem avisos sobre apps em tela cheia, detecção de ausência pelo bloqueio de tela e estatísticas.~~ ✅

### Contribuindo
Veja o [CONTRIBUTING.md](CONTRIBUTING.md).

### Licença
[GPL-2.0-or-later](LICENSE)

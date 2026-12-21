# Little Reminders

🇧🇷 [Versão em português](#português-brasil)

A KDE Plasma 6 widget that reminds you to **drink water** 💧 and **stand up** 🧍.

It sits in your panel as two small countdowns. When one runs out you get a notification, and the icon turns red until you confirm you did it.

## Features
- Two independent timers, shown in whole minutes. The countdown switches to `m:ss` only during the last minute, so it doesn't catch your eye.
- One notification per reminder, with a **Done** button.
- An overdue reminder **doesn't restart by itself**: the next cycle begins only when you confirm.
- Suspending the PC for a while restarts the *stand up* timer, since you've obviously left the desk.
- Timers survive Plasma restarts and reboots.
- English and Brazilian Portuguese, selectable in the settings.

## Usage
| Action | Result |
|---|---|
| Left click on a reminder | Done: restart its timer |
| Middle click on a reminder | Pause / resume |
| **Done** in the notification | Restart that timer |
| Hover | Tooltip with the next due times |

**Settings** (right click → *Configure Little Reminders…*):

| Setting | Default |
|---|---|
| Language (Automatic / English / Português) | Automatic |
| Water interval | 45 min |
| Stand-up interval | 50 min |
| Always show seconds (`mm:ss`) | off |
| Suspend time that resets *stand up* | 5 min |

The *Automatic* language follows the system's interface language, and falls back to English if it's anything other than Portuguese.

## Install
Requires KDE Plasma 6. Nothing to compile.

```bash
git clone <repo-url> little-reminders-kde
cd little-reminders-kde
kpackagetool6 -t Plasma/Applet -i .
```

Then right click the panel → *Add Widgets…* → **Little Reminders**.

To update after pulling changes, run `kpackagetool6 -t Plasma/Applet -u .` and then `systemctl --user restart plasma-plasmashell`.

To uninstall, run `kpackagetool6 -t Plasma/Applet -r com.thigas.littlereminders`.

## Roadmap
- **v2:** a popup with *drank* / *stood up* / *snooze 5 min*, one merged alert when both reminders are due close together, and a daily glass counter.
- **v3:** no notifications over fullscreen apps, idle detection without suspend, and statistics.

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
- Uma notificação por lembrete, com o botão **Feito**.
- Um lembrete vencido **não reinicia sozinho**: o próximo ciclo só começa quando você confirma.
- Suspender o PC por um tempo reinicia o timer de *levantar*, já que você obviamente saiu da mesa.
- Os timers continuam depois de reiniciar o Plasma ou o PC.
- Inglês e português do Brasil, escolhidos nas configurações.

### Uso
| Ação | Resultado |
|---|---|
| Clique esquerdo num lembrete | Feito: reinicia o timer |
| Clique do meio num lembrete | Pausa / retoma |
| **Feito** na notificação | Reinicia aquele timer |
| Passar o mouse | Tooltip com os próximos horários |

**Configurações** (botão direito → *Configurar Little Reminders…*):

| Opção | Padrão |
|---|---|
| Idioma (Automático / English / Português) | Automático |
| Intervalo da água | 45 min |
| Intervalo para levantar | 50 min |
| Sempre mostrar segundos (`mm:ss`) | desligado |
| Tempo de suspensão que zera o *levantar* | 5 min |

O idioma *Automático* segue o idioma da interface do sistema e usa inglês quando ele não é português.

### Instalação
Precisa do KDE Plasma 6. Não há nada para compilar.

```bash
git clone <url-do-repo> little-reminders-kde
cd little-reminders-kde
kpackagetool6 -t Plasma/Applet -i .
```

Depois clique com o botão direito no painel → *Adicionar widgets…* → **Little Reminders**.

Para atualizar depois de baixar mudanças, rode `kpackagetool6 -t Plasma/Applet -u .` e depois `systemctl --user restart plasma-plasmashell`.

Para desinstalar, rode `kpackagetool6 -t Plasma/Applet -r com.thigas.littlereminders`.

### Próximas versões
- **v2:** popup com *bebi* / *levantei* / *adiar 5 min*, um aviso só quando os dois lembretes vencem perto um do outro, e contador de copos do dia.
- **v3:** sem notificações sobre apps em tela cheia, detecção de ausência sem suspender o PC e estatísticas.

### Contribuindo
Veja o [CONTRIBUTING.md](CONTRIBUTING.md).

### Licença
[GPL-2.0-or-later](LICENSE)

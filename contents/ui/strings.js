.pragma library

// Per-widget translations. KDE's i18n() always follows the system locale and
// needs compiled .po/.mo catalogs; a plain dictionary lets the user pick the
// language in the widget settings without a build step.
//
// To add a language: copy the `en` block, translate it, give it a locale key
// (e.g. `es`), and add it to `languages` below.

var languages = ["auto", "en", "pt_BR"];

var strings = {
    en: {
        waterTitle: "Water",
        standTitle: "Stand up",
        waterNotify: "Time to drink some water 💧",
        standNotify: "Time to stand up and stretch 🧍",
        bothNotify: "Time to stand up and grab some water 💧🧍",
        notifyBody: "Click \"Done\" or the panel icon to restart.",
        done: "Done",
        snoozeNotify: "Snooze %1 min",
        snoozeShort: "+%1 min",
        paused: "paused",
        now: "now!",
        at: "at %1",
        tooltipHint: "Click: open · Click when red: done · Middle click: pause",
        glassesTooltip: "Glasses today: %1",

        drank: "Drank",
        stoodUp: "Stood up",
        pause: "Pause",
        resume: "Resume",
        inMin: "in %1 min",
        overdueFor: "%1 min overdue",
        dueNow: "due now",
        glassesToday: "Glasses today",
        removeGlass: "Remove a glass",
        addGlass: "Add a glass",
        statistics: "Statistics",
        lastDays: "Last 7 days",
        back: "Back",
        oneLess: "Today: one less",
        oneMore: "Today: one more",
        average: "average: %1",
        streak: "goal streak: %1",

        configGeneral: "General",
        language: "Language:",
        languageAuto: "Automatic (system)",
        sectionReminders: "Reminders",
        waterEvery: "Drink water every (min):",
        standEvery: "Stand up every (min):",
        snoozeFor: "Snooze for (min):",
        groupWindow: "Merge alerts due within (min):",
        groupWindowHint: "0 = never merge",
        sectionAlerts: "Alerts",
        repeatEvery: "Repeat while overdue every (min):",
        repeatHint: "0 = alert only once",
        alertSound: "Sound:",
        soundNever: "Never",
        soundRepeats: "Only when repeating or late",
        soundAlways: "Always",
        fullscreenHold: "Hold for at most (min):",
        fullscreenHoldHint: "0 = until fullscreen ends",
        sectionGlasses: "Glasses",
        glassGoalEnabled: "Use a daily goal",
        glassGoal: "Daily goal (glasses):",
        sectionPanel: "Panel",
        alwaysSeconds: "Always show seconds (mm:ss)",
        quietFullscreen: "Hold alerts while an app is fullscreen",
        idleReset: "Reset \"stand up\" after locked or suspended for (min):"
    },
    pt_BR: {
        waterTitle: "Água",
        standTitle: "Levantar",
        waterNotify: "Hora de tomar água 💧",
        standNotify: "Hora de levantar e se alongar 🧍",
        bothNotify: "Hora de levantar e pegar uma água 💧🧍",
        notifyBody: "Clique em \"Feito\" ou no ícone do painel para reiniciar.",
        done: "Feito",
        snoozeNotify: "Adiar %1 min",
        snoozeShort: "+%1 min",
        paused: "pausado",
        now: "agora!",
        at: "às %1",
        tooltipHint: "Clique: abrir · Clique no vermelho: feito · Clique do meio: pausar",
        glassesTooltip: "Copos hoje: %1",

        drank: "Bebi",
        stoodUp: "Levantei",
        pause: "Pausar",
        resume: "Retomar",
        inMin: "em %1 min",
        overdueFor: "vencido há %1 min",
        dueNow: "vence agora",
        glassesToday: "Copos hoje",
        removeGlass: "Tirar um copo",
        addGlass: "Somar um copo",
        statistics: "Estatísticas",
        lastDays: "Últimos 7 dias",
        back: "Voltar",
        oneLess: "Hoje: uma vez a menos",
        oneMore: "Hoje: uma vez a mais",
        average: "média: %1",
        streak: "dias na meta: %1",

        configGeneral: "Geral",
        language: "Idioma:",
        languageAuto: "Automático (sistema)",
        sectionReminders: "Lembretes",
        waterEvery: "Tomar água a cada (min):",
        standEvery: "Levantar a cada (min):",
        snoozeFor: "Adiar por (min):",
        groupWindow: "Agrupar avisos com até (min) de diferença:",
        groupWindowHint: "0 = nunca agrupar",
        sectionAlerts: "Avisos",
        repeatEvery: "Repetir enquanto vencido a cada (min):",
        repeatHint: "0 = avisar só uma vez",
        alertSound: "Som:",
        soundNever: "Nunca",
        soundRepeats: "Só ao repetir ou com atraso",
        soundAlways: "Sempre",
        fullscreenHold: "Segurar por no máximo (min):",
        fullscreenHoldHint: "0 = até sair da tela cheia",
        sectionGlasses: "Copos",
        glassGoalEnabled: "Usar meta diária",
        glassGoal: "Meta diária (copos):",
        sectionPanel: "Painel",
        alwaysSeconds: "Sempre mostrar segundos (mm:ss)",
        quietFullscreen: "Segurar avisos com app em tela cheia",
        idleReset: "Zerar \"levantar\" após bloqueio ou suspensão de (min):"
    }
};

// Language names are shown in their own language, whatever the UI language is.
var nativeNames = {
    en: "English",
    pt_BR: "Português (Brasil)"
};

// Turns the `language` setting ("auto", "en", "pt_BR") into a key of `strings`.
// "auto" (or an unknown value) maps the system locale to the closest language
// we have, defaulting to English.
function resolve(setting) {
    if (setting && setting !== "auto" && strings[setting]) {
        return setting;
    }
    return Qt.locale().name.indexOf("pt") === 0 ? "pt_BR" : "en";
}

// Looks up `key` in `lang`, falling back to English and then to the key itself
// so a missing translation is visible instead of an empty label.
// Any "%1" in the result is replaced by `arg`.
function tr(lang, key, arg) {
    var table = strings[lang] || strings.en;
    var text = table[key] !== undefined ? table[key]
             : strings.en[key] !== undefined ? strings.en[key]
             : key;
    return arg !== undefined ? text.replace("%1", arg) : text;
}

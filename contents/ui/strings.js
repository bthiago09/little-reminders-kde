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
        notifyBody: "Click \"Done\" or the panel icon to restart.",
        done: "Done",
        paused: "paused",
        now: "now!",
        at: "at %1",
        tooltipHint: "Click: done · Middle click: pause",

        configGeneral: "General",
        language: "Language:",
        languageAuto: "Automatic (system)",
        waterEvery: "Drink water every (min):",
        standEvery: "Stand up every (min):",
        panel: "Panel:",
        alwaysSeconds: "Always show seconds (mm:ss)",
        idleReset: "Reset \"stand up\" after suspend of (min):"
    },
    pt_BR: {
        waterTitle: "Água",
        standTitle: "Levantar",
        waterNotify: "Hora de tomar água 💧",
        standNotify: "Hora de levantar e se alongar 🧍",
        notifyBody: "Clique em \"Feito\" ou no ícone do painel para reiniciar.",
        done: "Feito",
        paused: "pausado",
        now: "agora!",
        at: "às %1",
        tooltipHint: "Clique: feito · Clique do meio: pausar",

        configGeneral: "Geral",
        language: "Idioma:",
        languageAuto: "Automático (sistema)",
        waterEvery: "Tomar água a cada (min):",
        standEvery: "Levantar a cada (min):",
        panel: "Painel:",
        alwaysSeconds: "Sempre mostrar segundos (mm:ss)",
        idleReset: "Zerar \"levantar\" após suspensão de (min):"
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

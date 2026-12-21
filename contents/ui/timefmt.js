.pragma library

// Rounding rules for remaining time, shared by the panel and the popup so
// both always agree. `ms` is time left: positive before due, negative after.

// Whole minutes left, rounded up so "1" means "less than a minute".
function minutesLeft(ms) {
    return Math.ceil(ms / 60000);
}

// Whole minutes overdue, rounded down so "1" appears after a full minute.
function minutesOver(ms) {
    return Math.floor(-ms / 60000);
}

function pad(n) {
    return n < 10 ? "0" + n : "" + n;
}

function mmss(ms) {
    var totalSec = Math.ceil(Math.abs(ms) / 1000);
    return Math.floor(totalSec / 60) + ":" + pad(totalSec % 60);
}

// Panel text: whole minutes, m:ss in the last minute (or always, with
// `showSeconds`), and "+N" once overdue.
function compact(ms, showSeconds) {
    if (ms <= 0) {
        return "+" + (showSeconds ? mmss(ms) : Math.max(1, minutesOver(ms)));
    }
    if (showSeconds || ms < 60000) {
        return mmss(ms);
    }
    return "" + minutesLeft(ms);
}

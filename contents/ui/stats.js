.pragma library

// Pure helpers over the daily history:
//   { "yyyy-MM-dd": { glasses: 5, stands: 3 }, ... }
// Days with nothing recorded are simply absent.

// Days kept besides today; also the longest streak we can tell.
var keepDays = 30;

function pad(n) {
    return n < 10 ? "0" + n : "" + n;
}

function key(date) {
    return date.getFullYear() + "-" + pad(date.getMonth() + 1) + "-" + pad(date.getDate());
}

// Local date `n` days before `day`. Built at noon so a daylight saving
// change can't push it into the neighboring day.
function daysBefore(day, n) {
    var p = day.split("-");
    return new Date(+p[0], +p[1] - 1, +p[2] - n, 12);
}

// Copy of `history` with `delta` added to one field of `day` (never below
// zero) and entries older than `keepDays` dropped.
function add(history, day, field, delta) {
    var oldest = key(daysBefore(day, keepDays));
    var result = {};
    for (var d in history) {
        if (d >= oldest) {
            result[d] = history[d];
        }
    }
    var entry = { glasses: count(history, day, "glasses"), stands: count(history, day, "stands") };
    entry[field] = Math.max(0, entry[field] + delta);
    result[day] = entry;
    return result;
}

function count(history, day, field) {
    return history[day] ? (history[day][field] || 0) : 0;
}

// The 7 days ending in `today`, oldest first: [{ date, value, isToday }].
function week(history, today, field) {
    var days = [];
    for (var i = 6; i >= 0; i--) {
        var date = daysBefore(today, i);
        days.push({ date: date, value: count(history, key(date), field), isToday: i === 0 });
    }
    return days;
}

// Mean of a week over the days above zero, so days with the PC off don't
// drag it down.
function average(history, today, field) {
    var sum = 0;
    var n = 0;
    for (var i = 0; i < 7; i++) {
        var value = count(history, key(daysBefore(today, i)), field);
        if (value > 0) {
            sum += value;
            n++;
        }
    }
    return n > 0 ? sum / n : 0;
}

// Days in a row with at least `goal` glasses. Today counts once it's met,
// but doesn't break the streak while it's still in progress.
function streak(history, today, goal) {
    var n = count(history, today, "glasses") >= goal ? 1 : 0;
    for (var i = 1; i <= keepDays; i++) {
        if (count(history, key(daysBefore(today, i)), "glasses") < goal) {
            break;
        }
        n++;
    }
    return n;
}

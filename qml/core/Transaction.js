// Pure transaction planning: path math, managed diffs, merge, verification, three-way restore.

var ABSENT = { absent: true };

function isPlainObject(value) {
    return value !== null && typeof value === "object" && !Array.isArray(value);
}

function clone(value) {
    return value === undefined ? undefined : JSON.parse(JSON.stringify(value));
}

function deepEqual(a, b) {
    if (a === b) return true;
    if (a === null || b === null) return false;
    if (typeof a !== typeof b) return false;
    if (typeof a !== "object") return false;
    if (Array.isArray(a) !== Array.isArray(b)) return false;
    if (Array.isArray(a)) {
        if (a.length !== b.length) return false;
        for (var i = 0; i < a.length; i++) if (!deepEqual(a[i], b[i])) return false;
        return true;
    }
    var ka = Object.keys(a), kb = Object.keys(b);
    if (ka.length !== kb.length) return false;
    for (var j = 0; j < ka.length; j++) {
        if (!Object.prototype.hasOwnProperty.call(b, ka[j])) return false;
        if (!deepEqual(a[ka[j]], b[ka[j]])) return false;
    }
    return true;
}

function parsePath(path) {
    if (Array.isArray(path)) return path.slice();
    return String(path).split(".").filter(function (part) { return part !== ""; });
}

function getPath(object, path) {
    var parts = parsePath(path);
    var current = object;
    for (var i = 0; i < parts.length; i++) {
        if (!isPlainObject(current) || !Object.prototype.hasOwnProperty.call(current, parts[i])) {
            return { exists: false, value: undefined };
        }
        current = current[parts[i]];
    }
    return { exists: true, value: current };
}

function setPath(object, path, value) {
    var parts = parsePath(path);
    var current = object;
    for (var i = 0; i < parts.length - 1; i++) {
        if (!isPlainObject(current[parts[i]])) current[parts[i]] = {};
        current = current[parts[i]];
    }
    current[parts[parts.length - 1]] = clone(value);
}

function deletePath(object, path) {
    var parts = parsePath(path);
    var current = object;
    for (var i = 0; i < parts.length - 1; i++) {
        if (!isPlainObject(current[parts[i]])) return;
        current = current[parts[i]];
    }
    delete current[parts[parts.length - 1]];
}

function plan(current, desired) {
    var paths = Object.keys(desired);
    var before = {};
    var after = {};
    for (var i = 0; i < paths.length; i++) {
        var path = paths[i];
        var existing = getPath(current, path);
        before[path] = existing.exists ? clone(existing.value) : { absent: true };
        var wanted = desired[path];
        after[path] = wanted === ABSENT || (wanted && wanted.absent === true) ? { absent: true } : clone(wanted);
    }
    return { managedPaths: paths, before: before, after: after };
}

function applyPlan(current, planObject) {
    var next = clone(current || {});
    var paths = planObject.managedPaths;
    for (var i = 0; i < paths.length; i++) {
        var path = paths[i];
        var value = planObject.after[path];
        if (value && value.absent === true) deletePath(next, path);
        else setPath(next, path, value);
    }
    return next;
}

function verify(document, planObject) {
    var mismatches = [];
    var paths = planObject.managedPaths;
    for (var i = 0; i < paths.length; i++) {
        var path = paths[i];
        var value = planObject.after[path];
        var actual = getPath(document, path);
        if (value && value.absent === true) {
            if (actual.exists) mismatches.push({ path: path, expected: "(absent)", actual: actual.value });
        } else if (!actual.exists || !deepEqual(actual.value, value)) {
            mismatches.push({ path: path, expected: value, actual: actual.exists ? actual.value : "(absent)" });
        }
    }
    return { ok: mismatches.length === 0, mismatches: mismatches };
}

// Three-way restore: only paths whose current value still equals the applied value are restored.
function restorePlan(snapshot, current) {
    var before = snapshot.before || {};
    var after = snapshot.after || {};
    var paths = snapshot.managedPaths || Object.keys(after);
    var desired = {};
    var conflicts = [];

    for (var i = 0; i < paths.length; i++) {
        var path = paths[i];
        var currentValue = getPath(current, path);
        var applied = after[path];
        var previous = before[path];
        var appliedValue = applied && applied.absent === true ? { absent: true } : applied;

        var matches = appliedValue && appliedValue.absent === true
            ? !currentValue.exists
            : currentValue.exists && deepEqual(currentValue.value, appliedValue);

        if (!matches) {
            conflicts.push({
                path: path,
                expected: appliedValue,
                actual: currentValue.exists ? currentValue.value : "(absent)"
            });
            continue;
        }
        desired[path] = previous && previous.absent === true ? { absent: true } : clone(previous);
    }

    return { desired: desired, conflicts: conflicts };
}

function outcome(written, observed, verified) {
    if (!written) return "failed";
    if (verified) return "verified";
    if (observed) return "applied";
    return "written";
}

function summarizePlan(planObject) {
    var changed = 0;
    var paths = planObject.managedPaths;
    for (var i = 0; i < paths.length; i++) {
        if (!deepEqual(planObject.before[paths[i]], planObject.after[paths[i]])) changed++;
    }
    return { total: paths.length, changed: changed, unchanged: paths.length - changed };
}

if (typeof module !== "undefined" && module.exports) {
    module.exports = {
        ABSENT: ABSENT,
        parsePath: parsePath,
        getPath: getPath,
        setPath: setPath,
        deletePath: deletePath,
        plan: plan,
        applyPlan: applyPlan,
        verify: verify,
        restorePlan: restorePlan,
        outcome: outcome,
        summarizePlan: summarizePlan,
        deepEqual: deepEqual
    };
}

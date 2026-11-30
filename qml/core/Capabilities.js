// Capability resolution. The manifest is data; this file only reasons about it.

function parseVersion(value) {
    var parts = String(value || "").split(".");
    if (parts.length !== 3) return null;
    var nums = [];
    for (var i = 0; i < 3; i++) {
        var n = Number(parts[i]);
        if (!isFinite(n) || n < 0 || Math.floor(n) !== n) return null;
        nums.push(n);
    }
    return { major: nums[0], minor: nums[1], patch: nums[2] };
}

function compareVersions(a, b) {
    var va = typeof a === "string" ? parseVersion(a) : a;
    var vb = typeof b === "string" ? parseVersion(b) : b;
    if (!va || !vb) return 0;
    if (va.major !== vb.major) return va.major < vb.major ? -1 : 1;
    if (va.minor !== vb.minor) return va.minor < vb.minor ? -1 : 1;
    if (va.patch !== vb.patch) return va.patch < vb.patch ? -1 : 1;
    return 0;
}

function featureVersion(features, name) {
    if (!features) return 0;
    var value = features[name];
    if (value === true) return 1;
    if (value === undefined || value === null) return 0;
    var n = Number(value);
    return isFinite(n) ? n : 0;
}

function evaluate(manifest, context) {
    context = context || {};
    var result = {
        readOnly: false,
        reason: "",
        shellVersion: context.shellVersion || "",
        features: {
            barStyleResolver: featureVersion(context.features, "barStyleResolver"),
            previewState: featureVersion(context.features, "previewState")
        },
        modules: {},
        globals: {},
        warnings: []
    };

    if (!manifest || !manifest.modules) {
        result.readOnly = true;
        result.reason = "Capability manifest is missing or unreadable.";
        return result;
    }

    var version = parseVersion(context.shellVersion);
    var minimum = String((manifest.shell && manifest.shell.min) || "0.0.0");
    var testedMinor = String((manifest.shell && manifest.shell.testedMinor) || "");

    if (!version) {
        result.readOnly = true;
        result.reason = "Serpantinum version could not be determined.";
        return result;
    }
    if (compareVersions(version, minimum) < 0) {
        result.readOnly = true;
        result.reason = "Serpantinum " + context.shellVersion + " is older than the supported minimum " + minimum + ".";
        return result;
    }

    var tested = parseVersion(testedMinor + ".0");
    if (tested && (version.major > tested.major || (version.major === tested.major && version.minor > tested.minor))) {
        result.readOnly = true;
        result.reason = "Serpantinum " + context.shellVersion + " is newer than the tested " + testedMinor + ".x range.";
        return result;
    }

    var registry = context.registry || [];
    var resolver = result.features.barStyleResolver;
    var preview = result.features.previewState;

    var ids = Object.keys(manifest.modules);
    for (var i = 0; i < ids.length; i++) {
        var id = ids[i];
        var entry = manifest.modules[id];
        var present = registry.length === 0 || registry.indexOf(id) !== -1;
        var info = {
            id: id,
            name: entry.name || id,
            face: entry.face || "",
            variants: entry.variants || [],
            status: entry.status || "partial",
            roles: [],
            geometry: [],
            previewStates: [],
            reasons: []
        };

        if (!present) {
            info.status = "unavailable";
            info.reasons.push("Not registered in this Serpantinum version.");
            result.modules[id] = info;
            continue;
        }

        if (entry.status === "none") {
            info.status = "none";
            info.reasons.push("This module exposes no supported visual properties.");
            result.modules[id] = info;
            continue;
        }

        var needs = entry.requires || {};
        var resolverOk = !needs.barStyleResolver || resolver >= Number(needs.barStyleResolver);
        var previewOk = !needs.previewState || preview >= Number(needs.previewState);

        if (resolverOk) {
            info.roles = (entry.roles || []).slice();
            info.geometry = (entry.geometry || []).slice();
        } else {
            info.reasons.push("Per-module styling requires the Serpantinum palette resolver (PR-2).");
        }
        if (previewOk) {
            info.previewStates = (entry.previewStates || []).slice();
        } else if ((entry.previewStates || []).length > 0) {
            info.reasons.push("Synthetic states require the Serpantinum preview contract (PR-3).");
        }

        if (info.roles.length === 0 && info.geometry.length === 0 && info.previewStates.length === 0) {
            info.status = "none";
        } else if (!resolverOk || !previewOk) {
            info.status = "partial";
        }

        result.modules[id] = info;
    }

    for (var r = 0; r < registry.length; r++) {
        if (!manifest.modules[registry[r]]) {
            result.modules[registry[r]] = {
                id: registry[r],
                name: registry[r],
                face: "",
                variants: [],
                status: "detected",
                roles: [],
                geometry: [],
                previewStates: [],
                reasons: ["Detected in the shell, not yet described by this Studio version."]
            };
            result.warnings.push("Unsupported module detected: " + registry[r]);
        }
    }

    var globalIds = Object.keys(manifest.global || {});
    for (var g = 0; g < globalIds.length; g++) result.globals[globalIds[g]] = true;

    return result;
}

function supportsRole(capabilities, moduleId, role) {
    var module = capabilities && capabilities.modules ? capabilities.modules[moduleId] : null;
    return !!module && module.roles.indexOf(role) !== -1;
}

function supportsState(capabilities, moduleId, scenario) {
    var module = capabilities && capabilities.modules ? capabilities.modules[moduleId] : null;
    return !!module && module.previewStates.indexOf(scenario) !== -1;
}

function statusLabel(status) {
    var labels = {
        unavailable: "Unavailable",
        none: "No supported visual properties",
        partial: "Partially supported",
        detected: "Detected, not yet supported",
        full: "Fully supported"
    };
    return labels[status] || status;
}

if (typeof module !== "undefined" && module.exports) {
    module.exports = {
        parseVersion: parseVersion,
        compareVersions: compareVersions,
        evaluate: evaluate,
        supportsRole: supportsRole,
        supportsState: supportsState,
        statusLabel: statusLabel
    };
}

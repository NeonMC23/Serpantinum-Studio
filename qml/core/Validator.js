// Strict validator for .sstudio.json theme documents.
// Pure functions; the same code runs in QML and in Qt Quick Test.

var MAX_BYTES = 262144;
var MAX_MODULES = 64;
var MAX_GROUPS = 64;

var PALETTE = [
    "base", "mantle", "crust", "surface0", "surface1", "surface2",
    "overlay0", "overlay1", "overlay2", "text", "subtext0", "subtext1",
    "blue", "sapphire", "peach", "green", "red", "mauve", "pink",
    "yellow", "maroon", "teal"
];

var EDITOR_ONLY = ["lavender", "sky", "flamingo", "rosewater"];

var ROLES = [
    "background", "foreground", "accent", "border",
    "hoverBackground", "hoverForeground", "activeBackground", "activeForeground"
];

var COLOR_ROLES = ROLES;
var TOP_LEVEL = ["$schema", "schemaVersion", "kind", "metadata", "compatibility", "bar", "theme", "palette"];

var KNOWN_MODULES = [
    "left", "workspaces", "focus", "media", "vis", "tray", "timedate",
    "info", "weather", "sysmon", "kb", "wifi", "bt", "vol", "bat"
];

var HEX_COLOR = /^#[0-9A-Fa-f]{6}([0-9A-Fa-f]{2})?$/;
var MODULE_ID = /^[a-z][a-z0-9-]{1,23}$/;
var GROUP_ID = /^g_[a-z0-9-]{1,32}$/;
var SEMVER = /^[0-9]+\.[0-9]+\.[0-9]+$/;

function isPlainObject(value) {
    return value !== null && typeof value === "object" && !Array.isArray(value);
}

function utf8Length(text) {
    var bytes = 0;
    for (var i = 0; i < text.length; i++) {
        var code = text.charCodeAt(i);
        if (code < 0x80) bytes += 1;
        else if (code < 0x800) bytes += 2;
        else if (code >= 0xD800 && code <= 0xDBFF) { bytes += 4; i++; }
        else bytes += 3;
    }
    return bytes;
}

function hasControlCharacters(text) {
    for (var i = 0; i < text.length; i++) {
        var code = text.charCodeAt(i);
        if (code < 0x20 || code === 0x7F) return true;
    }
    return false;
}

// Detects duplicate keys in raw JSON text before JSON.parse can silently overwrite them.
function findDuplicateKeys(text) {
    var duplicates = [];
    var stack = [];
    var inString = false;
    var escaped = false;
    var stringStart = -1;

    function top() { return stack.length ? stack[stack.length - 1] : null; }

    for (var i = 0; i < text.length; i++) {
        var ch = text.charAt(i);

        if (inString) {
            if (escaped) { escaped = false; continue; }
            if (ch === "\\") { escaped = true; continue; }
            if (ch === "\"") {
                inString = false;
                var value = text.substring(stringStart + 1, i);
                var frame = top();
                if (frame && frame.type === "object" && frame.expectKey) {
                    if (frame.keys.indexOf(value) !== -1) {
                        duplicates.push({ key: value, depth: stack.length });
                    } else {
                        frame.keys.push(value);
                    }
                    frame.expectKey = false;
                }
            }
            continue;
        }

        if (ch === "\"") { inString = true; stringStart = i; continue; }
        if (ch === "{") { stack.push({ type: "object", keys: [], expectKey: true }); continue; }
        if (ch === "[") { stack.push({ type: "array" }); continue; }
        if (ch === "}" || ch === "]") { stack.pop(); continue; }
        if (ch === ":") {
            var f = top();
            if (f && f.type === "object") f.expectKey = false;
            continue;
        }
        if (ch === ",") {
            var g = top();
            if (g && g.type === "object") g.expectKey = true;
            continue;
        }
    }
    return duplicates;
}

function fail(errors, path, message) {
    errors.push({ path: path, message: message });
}

function isColor(value) {
    return typeof value === "string" && HEX_COLOR.test(value);
}

function checkAllowedKeys(object, allowed, path, errors) {
    var keys = Object.keys(object);
    for (var i = 0; i < keys.length; i++) {
        if (allowed.indexOf(keys[i]) === -1) {
            fail(errors, path + "." + keys[i], "unknown property");
        }
    }
}

function validateMetadata(meta, errors) {
    if (!isPlainObject(meta)) {
        fail(errors, "metadata", "must be an object");
        return;
    }
    checkAllowedKeys(meta, ["name", "description", "author", "createdWith"], "metadata", errors);
    if (typeof meta.name !== "string" || meta.name.length < 1 || meta.name.length > 64
            || hasControlCharacters(meta.name)) {
        fail(errors, "metadata.name", "must be a non-empty string of at most 64 characters without control characters");
    }
    var limits = { description: 280, author: 64, createdWith: 64 };
    var names = Object.keys(limits);
    for (var i = 0; i < names.length; i++) {
        var key = names[i];
        if (meta[key] === undefined) continue;
        if (typeof meta[key] !== "string" || meta[key].length > limits[key] || hasControlCharacters(meta[key])) {
            fail(errors, "metadata." + key, "must be a string of at most " + limits[key] + " characters");
        }
    }
}

function validateCompatibility(compat, errors) {
    if (!isPlainObject(compat)) {
        fail(errors, "compatibility", "must be an object");
        return;
    }
    checkAllowedKeys(compat, ["minShellVersion", "testedShellVersions", "requiresFeatures"], "compatibility", errors);
    if (compat.minShellVersion !== undefined && !SEMVER.test(String(compat.minShellVersion))) {
        fail(errors, "compatibility.minShellVersion", "must be a semantic version such as 2.6.0");
    }
    if (compat.testedShellVersions !== undefined) {
        if (!Array.isArray(compat.testedShellVersions) || compat.testedShellVersions.length > 8) {
            fail(errors, "compatibility.testedShellVersions", "must be an array of at most 8 versions");
        } else {
            for (var i = 0; i < compat.testedShellVersions.length; i++) {
                if (!SEMVER.test(String(compat.testedShellVersions[i]))) {
                    fail(errors, "compatibility.testedShellVersions[" + i + "]", "invalid version");
                }
            }
        }
    }
    if (compat.requiresFeatures !== undefined) {
        var allowed = ["barStyleResolver", "groupColorsLive", "previewState"];
        if (!Array.isArray(compat.requiresFeatures) || compat.requiresFeatures.length > 8) {
            fail(errors, "compatibility.requiresFeatures", "must be an array of at most 8 feature names");
        } else {
            for (var j = 0; j < compat.requiresFeatures.length; j++) {
                if (allowed.indexOf(compat.requiresFeatures[j]) === -1) {
                    fail(errors, "compatibility.requiresFeatures[" + j + "]", "unknown feature");
                }
            }
        }
    }
}

function validateModuleStyles(modules, errors, warnings, knownModules) {
    if (!isPlainObject(modules)) {
        fail(errors, "bar.modules", "must be an object");
        return;
    }
    var ids = Object.keys(modules);
    if (ids.length > MAX_MODULES) fail(errors, "bar.modules", "at most " + MAX_MODULES + " modules");
    for (var i = 0; i < ids.length; i++) {
        var id = ids[i];
        var base = "bar.modules." + id;
        if (!MODULE_ID.test(id)) {
            fail(errors, base, "invalid module id");
            continue;
        }
        if (knownModules && knownModules.indexOf(id) === -1) {
            warnings.push({ path: base, message: "module is not registered in this Serpantinum version; it will not be applied" });
        }
        var style = modules[id];
        if (!isPlainObject(style)) {
            fail(errors, base, "must be an object");
            continue;
        }
        var keys = Object.keys(style);
        if (keys.length === 0) fail(errors, base, "must contain at least one property");
        for (var j = 0; j < keys.length; j++) {
            var key = keys[j];
            var path = base + "." + key;
            if (key === "radius") {
                if (typeof style.radius !== "number" || Math.floor(style.radius) !== style.radius
                        || style.radius < 0 || style.radius > 32) {
                    fail(errors, path, "radius must be an integer between 0 and 32");
                }
            } else if (COLOR_ROLES.indexOf(key) !== -1) {
                if (!isColor(style[key])) fail(errors, path, "must be a hex colour such as #AABBCC");
            } else {
                fail(errors, path, "unknown style property");
            }
        }
    }
}

function validateBar(bar, errors, warnings, knownModules) {
    if (!isPlainObject(bar)) {
        fail(errors, "bar", "must be an object");
        return;
    }
    checkAllowedKeys(bar, ["scope", "global", "modules", "groups"], "bar", errors);
    if (bar.scope !== undefined && bar.scope !== "global") {
        fail(errors, "bar.scope", "only the global scope is supported in schema version 1");
    }
    if (bar.global !== undefined) {
        var g = bar.global;
        if (!isPlainObject(g)) {
            fail(errors, "bar.global", "must be an object");
        } else {
            checkAllowedKeys(g, ["height", "style", "distinctPills"], "bar.global", errors);
            if (g.height !== undefined && (typeof g.height !== "number" || g.height < 24 || g.height > 96 || Math.floor(g.height) !== g.height)) {
                fail(errors, "bar.global.height", "must be an integer between 24 and 96");
            }
            if (g.style !== undefined && ["fill", "solid"].indexOf(g.style) === -1) {
                fail(errors, "bar.global.style", "must be fill or solid");
            }
            if (g.distinctPills !== undefined && typeof g.distinctPills !== "boolean") {
                fail(errors, "bar.global.distinctPills", "must be a boolean");
            }
        }
    }
    if (bar.modules !== undefined) validateModuleStyles(bar.modules, errors, warnings, knownModules);
    if (bar.groups !== undefined) {
        if (!isPlainObject(bar.groups)) {
            fail(errors, "bar.groups", "must be an object");
        } else {
            var groups = Object.keys(bar.groups);
            if (groups.length > MAX_GROUPS) fail(errors, "bar.groups", "at most " + MAX_GROUPS + " groups");
            for (var i = 0; i < groups.length; i++) {
                var path = "bar.groups." + groups[i];
                if (!GROUP_ID.test(groups[i])) fail(errors, path, "invalid group id (expected g_<name>)");
                if (!isColor(bar.groups[groups[i]])) fail(errors, path, "must be a hex colour");
            }
        }
    }
}

function validateThemeSection(theme, errors) {
    if (!isPlainObject(theme)) {
        fail(errors, "theme", "must be an object");
        return;
    }
    checkAllowedKeys(theme, ["radius", "elementOpacity", "blurBackground", "blurStyle"], "theme", errors);
    if (theme.radius !== undefined && (typeof theme.radius !== "number" || theme.radius < 0 || theme.radius > 32 || Math.floor(theme.radius) !== theme.radius)) {
        fail(errors, "theme.radius", "must be an integer between 0 and 32");
    }
    if (theme.elementOpacity !== undefined && (typeof theme.elementOpacity !== "number" || theme.elementOpacity < 0 || theme.elementOpacity > 100 || Math.floor(theme.elementOpacity) !== theme.elementOpacity)) {
        fail(errors, "theme.elementOpacity", "must be an integer between 0 and 100");
    }
    if (theme.blurBackground !== undefined && typeof theme.blurBackground !== "boolean") {
        fail(errors, "theme.blurBackground", "must be a boolean");
    }
    if (theme.blurStyle !== undefined && ["blur", "liquid"].indexOf(theme.blurStyle) === -1) {
        fail(errors, "theme.blurStyle", "must be blur or liquid");
    }
}

function validatePalette(palette, errors, warnings) {
    if (!isPlainObject(palette)) {
        fail(errors, "palette", "must be an object");
        return;
    }
    checkAllowedKeys(palette, ["apply", "colors"], "palette", errors);
    if (palette.apply !== undefined && typeof palette.apply !== "boolean") {
        fail(errors, "palette.apply", "must be a boolean");
    }
    if (!isPlainObject(palette.colors)) {
        fail(errors, "palette.colors", "must be an object");
        return;
    }
    var keys = Object.keys(palette.colors);
    if (keys.length < 1 || keys.length > 22) fail(errors, "palette.colors", "must contain between 1 and 22 colours");
    for (var i = 0; i < keys.length; i++) {
        var key = keys[i];
        var path = "palette.colors." + key;
        if (PALETTE.indexOf(key) === -1) {
            if (EDITOR_ONLY.indexOf(key) !== -1) {
                fail(errors, path, "editor-only palette name, not applied by Serpantinum");
            } else {
                fail(errors, path, "unknown palette colour");
            }
            continue;
        }
        if (!isColor(palette.colors[key])) fail(errors, path, "must be a hex colour");
    }
    if (keys.length === 22) {
        for (var j = 0; j < PALETTE.length; j++) {
            if (keys.indexOf(PALETTE[j]) === -1) warnings.push({ path: "palette.colors", message: "partial palette: " + PALETTE[j] + " is missing" });
        }
    }
}

function validate(text, options) {
    options = options || {};
    var errors = [];
    var warnings = [];
    var knownModules = options.knownModules || KNOWN_MODULES;
    var maxBytes = options.maxBytes || MAX_BYTES;

    if (typeof text !== "string") {
        return { ok: false, errors: [{ path: "", message: "document must be text" }], warnings: [], theme: null, legacy: false };
    }
    if (utf8Length(text) > maxBytes) {
        return { ok: false, errors: [{ path: "", message: "document exceeds " + maxBytes + " bytes" }], warnings: [], theme: null, legacy: false };
    }

    var duplicates = findDuplicateKeys(text);
    if (duplicates.length > 0) {
        for (var d = 0; d < duplicates.length; d++) {
            fail(errors, "", "duplicate key: " + duplicates[d].key);
        }
        return { ok: false, errors: errors, warnings: warnings, theme: null, legacy: false };
    }

    var data;
    try {
        data = JSON.parse(text);
    } catch (e) {
        return { ok: false, errors: [{ path: "", message: "malformed JSON: " + e.message }], warnings: [], theme: null, legacy: false };
    }

    if (!isPlainObject(data)) {
        return { ok: false, errors: [{ path: "", message: "document must be a JSON object" }], warnings: [], theme: null, legacy: false };
    }

    var legacy = false;
    if (data.schemaVersion === undefined && isPlainObject(data.colors)) {
        legacy = true;
        var legacyName = typeof data.name === "string" && data.name !== "" ? data.name : "Imported palette";
        var converted = {
            schemaVersion: 1,
            kind: "serpantinum-studio-theme",
            metadata: { name: legacyName },
            palette: { apply: false, colors: {} }
        };
        var legacyKeys = Object.keys(data.colors);
        for (var lk = 0; lk < legacyKeys.length; lk++) {
            if (PALETTE.indexOf(legacyKeys[lk]) !== -1 && isColor(data.colors[legacyKeys[lk]])) {
                converted.palette.colors[legacyKeys[lk]] = data.colors[legacyKeys[lk]];
            } else {
                warnings.push({ path: "colors." + legacyKeys[lk], message: "ignored legacy palette entry" });
            }
        }
        if (Object.keys(converted.palette.colors).length === 0) {
            return { ok: false, errors: [{ path: "colors", message: "legacy palette contains no applicable colours" }], warnings: warnings, theme: null, legacy: true };
        }
        warnings.push({ path: "", message: "legacy palette-only theme converted; no bar styling included" });
        return { ok: true, errors: [], warnings: warnings, theme: converted, legacy: true };
    }

    checkAllowedKeys(data, TOP_LEVEL, "", errors);
    if (data.schemaVersion !== 1) {
        fail(errors, "schemaVersion", data.schemaVersion === undefined ? "is required" : "must be 1");
    }
    if (data.kind !== "serpantinum-studio-theme") {
        fail(errors, "kind", "must be serpantinum-studio-theme");
    }
    if (data.$schema !== undefined && typeof data.$schema !== "string") {
        fail(errors, "$schema", "must be a string");
    }

    validateMetadata(data.metadata, errors);
    if (data.compatibility !== undefined) validateCompatibility(data.compatibility, errors);
    if (data.bar !== undefined) validateBar(data.bar, errors, warnings, knownModules);
    if (data.theme !== undefined) validateThemeSection(data.theme, errors);
    if (data.palette !== undefined) validatePalette(data.palette, errors, warnings);

    if (data.bar === undefined && data.theme === undefined && data.palette === undefined) {
        fail(errors, "", "at least one of bar, theme or palette is required");
    }

    return {
        ok: errors.length === 0,
        errors: errors,
        warnings: warnings,
        theme: errors.length === 0 ? data : null,
        legacy: legacy
    };
}

function errorText(result) {
    var lines = [];
    for (var i = 0; i < result.errors.length; i++) {
        var e = result.errors[i];
        lines.push((e.path === "" ? "(document)" : e.path) + ": " + e.message);
    }
    return lines.join("\n");
}

if (typeof module !== "undefined" && module.exports) {
    module.exports = {
        MAX_BYTES: MAX_BYTES,
        PALETTE: PALETTE,
        EDITOR_ONLY: EDITOR_ONLY,
        ROLES: ROLES,
        KNOWN_MODULES: KNOWN_MODULES,
        validate: validate,
        findDuplicateKeys: findDuplicateKeys,
        errorText: errorText,
        isColor: isColor
    };
}

// Shared formatting, colour and comparison helpers.
// Pure functions; usable from QML and from Qt Quick Test.

var HEX_COLOR = /^#[0-9A-Fa-f]{6}([0-9A-Fa-f]{2})?$/;

function isHexColor(value) {
    return typeof value === "string" && HEX_COLOR.test(value);
}

function clamp(value, minimum, maximum) {
    var n = Number(value);
    if (isNaN(n)) return minimum;
    return Math.max(minimum, Math.min(maximum, n));
}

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

function rgb(color) {
    if (!isHexColor(color)) return null;
    return {
        r: parseInt(color.substr(1, 2), 16) / 255,
        g: parseInt(color.substr(3, 2), 16) / 255,
        b: parseInt(color.substr(5, 2), 16) / 255
    };
}

function channelLuminance(value) {
    return value <= 0.03928 ? value / 12.92 : Math.pow((value + 0.055) / 1.055, 2.4);
}

function luminance(color) {
    var c = rgb(color);
    if (!c) return 0;
    return 0.2126 * channelLuminance(c.r) + 0.7152 * channelLuminance(c.g) + 0.0722 * channelLuminance(c.b);
}

function contrastRatio(a, b) {
    var la = luminance(a), lb = luminance(b);
    var light = Math.max(la, lb), dark = Math.min(la, lb);
    return (light + 0.05) / (dark + 0.05);
}

function readableOn(background, dark, light) {
    if (!isHexColor(background)) return dark;
    return contrastRatio(background, dark) >= contrastRatio(background, light) ? dark : light;
}

function slugify(name) {
    var slug = String(name || "")
        .toLowerCase()
        .replace(/[^a-z0-9]+/g, "-")
        .replace(/^-+|-+$/g, "")
        .substr(0, 64);
    return slug === "" ? "theme" : slug;
}

function formatBytes(bytes) {
    if (bytes < 1024) return bytes + " B";
    if (bytes < 1024 * 1024) return (bytes / 1024).toFixed(1) + " KiB";
    return (bytes / (1024 * 1024)).toFixed(1) + " MiB";
}

if (typeof module !== "undefined" && module.exports) {
    module.exports = {
        isHexColor: isHexColor,
        clamp: clamp,
        isPlainObject: isPlainObject,
        clone: clone,
        deepEqual: deepEqual,
        utf8Length: utf8Length,
        luminance: luminance,
        contrastRatio: contrastRatio,
        readableOn: readableOn,
        slugify: slugify,
        formatBytes: formatBytes
    };
}

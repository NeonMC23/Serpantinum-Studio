// Theme library helpers: names, filenames, document construction.

function slugify(name) {
    var slug = String(name || "").toLowerCase()
        .replace(/[^a-z0-9]+/g, "-")
        .replace(/^-+|-+$/g, "")
        .substr(0, 48);
    return slug === "" ? "theme" : slug;
}

function uniqueName(existing, base) {
    var name = String(base || "Theme").trim();
    if (name === "") name = "Theme";
    var taken = existing || [];
    if (taken.indexOf(name) === -1) return name;
    var n = 2;
    while (taken.indexOf(name + " " + n) !== -1) n++;
    return name + " " + n;
}

function fileName(name, existingPaths) {
    var base = slugify(name);
    var files = existingPaths || [];
    var candidate = base + ".sstudio.json";
    var n = 2;
    while (files.indexOf(candidate) !== -1) {
        candidate = base + "-" + n + ".sstudio.json";
        n++;
    }
    return candidate;
}

function buildDocument(settings, name, includePalette, shellVersion) {
    var doc = {
        schemaVersion: 1,
        kind: "serpantinum-studio-theme",
        metadata: { name: String(name || "Theme") },
        compatibility: { minShellVersion: String(shellVersion || "2.6.0") },
        bar: { scope: "global", global: {}, modules: {} },
        theme: {}
    };
    if (settings && settings.bar) {
        if (settings.bar.height !== undefined) doc.bar.global.height = settings.bar.height;
        if (settings.bar.style !== undefined) doc.bar.global.style = settings.bar.style;
        if (settings.bar.distinctPills !== undefined) doc.bar.global.distinctPills = settings.bar.distinctPills;
        if (settings.bar.moduleStyles) doc.bar.modules = JSON.parse(JSON.stringify(settings.bar.moduleStyles));
        if (settings.bar.groupColors) doc.bar.groups = JSON.parse(JSON.stringify(settings.bar.groupColors));
    }
    if (settings && settings.theme) {
        if (settings.theme.borderRadius !== undefined) doc.theme.radius = settings.theme.borderRadius;
        if (settings.theme.elementOpacity !== undefined) doc.theme.elementOpacity = settings.theme.elementOpacity;
        if (settings.theme.blurBackground !== undefined) doc.theme.blurBackground = settings.theme.blurBackground;
        if (settings.theme.blurStyle !== undefined) doc.theme.blurStyle = settings.theme.blurStyle;
        if (includePalette && settings.theme.colors) {
            doc.palette = { apply: false, colors: JSON.parse(JSON.stringify(settings.theme.colors)) };
        }
    }
    return doc;
}

function renameDocument(doc, newName) {
    var copy = JSON.parse(JSON.stringify(doc));
    if (!copy.metadata) copy.metadata = {};
    copy.metadata.name = String(newName || "").trim();
    return copy;
}

function duplicateDocument(doc, newName) {
    return renameDocument(doc, newName);
}

function validateName(name) {
    var value = String(name || "").trim();
    if (value.length < 1) return "Name is required.";
    if (value.length > 64) return "Name must be at most 64 characters.";
    for (var i = 0; i < value.length; i++) {
        var code = value.charCodeAt(i);
        if (code < 0x20 || code === 0x7F) return "Name contains control characters.";
    }
    return "";
}

if (typeof module !== "undefined" && module.exports) {
    module.exports = {
        slugify: slugify,
        uniqueName: uniqueName,
        fileName: fileName,
        buildDocument: buildDocument,
        renameDocument: renameDocument,
        duplicateDocument: duplicateDocument,
        validateName: validateName
    };
}

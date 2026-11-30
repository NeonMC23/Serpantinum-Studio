import QtQuick
import Quickshell
import Quickshell.Io

import "core/Validator.js" as Validator
import "core/Capabilities.js" as Capabilities
import "core/Transaction.js" as Transaction
import "core/Format.js" as Format
import "core/ThemeLibrary.js" as ThemeLibrary

Item {
    id: backend
    visible: false

    readonly property string home: Quickshell.env("HOME") || ""
    readonly property string shellRoot: Quickshell.env("SERPANTINUM_DIR") || (home + "/.local/share/serpantinum/src")
    readonly property string configDir: (Quickshell.env("XDG_CONFIG_HOME") || (home + "/.config")) + "/serpantinum"
    readonly property bool standalone: Quickshell.env("STUDIO_STANDALONE") === "1"
    readonly property bool developmentCopy: Quickshell.env("STUDIO_DEV_COPY") === "1"
    readonly property string installedSettingsPath: configDir + "/settings.json"
    readonly property string settingsPath: Quickshell.env("QS_SETTINGS") || (configDir + "/settings.json")
    readonly property string providerPath: configDir + "/guide-tabs.json"
    readonly property string stateDir: (Quickshell.env("XDG_STATE_HOME") || (home + "/.local/state")) + "/serpantinum-studio"
    readonly property string snapshotsDir: stateDir + "/snapshots"
    readonly property string journalPath: stateDir + "/journal.json"
    readonly property string helperPath: decodeURIComponent(String(Qt.resolvedUrl("../bin/studio-fileio")).replace(/^file:\/\//, ""))
    readonly property string manifestPath: decodeURIComponent(String(Qt.resolvedUrl("../share/capabilities.json")).replace(/^file:\/\//, ""))
    readonly property string studioVersion: "0.1.0-dev"

    property var settings: ({})
    property string settingsText: ""
    property bool settingsReady: false
    property string settingsError: ""

    property var manifest: null
    property string shellVersion: ""
    property var registry: []
    property bool resolverPresent: false
    property bool previewPresent: false
    property bool providerPresent: false
    property var capabilities: ({ modules: {}, globals: {}, readOnly: true, reason: "Not evaluated." })

    property string selectedModule: "sysmon"
    property var draft: ({})
    property var globalDraft: ({})
    property var previewPalette: ({})
    property var importedTheme: null
    property string importPath: ""
    property string importStatus: ""
    property bool importLegacy: false
    property string previewScenario: ""
    property bool previewHovered: false
    property bool previewActive: false
    property var previewState: null

    property string transactionState: "idle"
    property string lastOutcome: ""
    property string lastError: ""
    property var lastPlanSummary: ({ total: 0, changed: 0, unchanged: 0 })
    property var snapshots: []
    readonly property string themesDir: (Quickshell.env("XDG_DATA_HOME") || (home + "/.local/share")) + "/serpantinum-studio/themes"
    property var library: []
    property string libraryError: ""
    property string libraryBusy: ""
    property bool interrupted: false
    property var journal: null

    property var _pendingPlan: null
    property string _pendingReason: ""
    property string _pendingExpected: ""
    property string _pendingSnapshotPath: ""
    property string _pendingSnapshotText: ""
    property bool _verifyPending: false

    readonly property var palette: (settings && settings.theme && settings.theme.colors) ? settings.theme.colors : ({})
    readonly property color uiBase: palette.base || "#101713"
    readonly property color uiMantle: palette.mantle || "#151E19"
    readonly property color uiSurface: palette.surface0 || "#202D25"
    readonly property color uiSurfaceAlt: palette.surface1 || "#29382E"
    readonly property color uiText: palette.text || "#D5DED3"
    readonly property color uiSubtext: palette.subtext0 || "#A1B0A0"
    readonly property color uiAccent: palette.blue || "#819B9B"
    readonly property color uiGreen: palette.green || "#78966C"
    readonly property color uiRed: palette.red || "#C47770"
    readonly property color uiYellow: palette.yellow || "#B6AD7A"

    function cleanUrl(url) {
        return decodeURIComponent(String(url).replace(/^file:\/\//, ""));
    }

    function readView(view) {
        var value = typeof view.text === "function" ? view.text() : view.text;
        return typeof value === "string" ? value : "";
    }

    function reload() {
        settingsView.reload();
        versionView.reload();
        registryView.reload();
        faceBaseView.reload();
        previewWidgetView.reload();
        manifestView.reload();
        providerView.reload();
    }

    function parseSettings(text) {
        try {
            var parsed = JSON.parse(text);
            if (parsed === null || typeof parsed !== "object" || Array.isArray(parsed)) throw new Error("not an object");
            settings = parsed;
            settingsText = text;
            settingsError = "";
            settingsReady = true;
            recompute();
        } catch (e) {
            settingsError = "settings.json: " + e.message;
            settingsReady = false;
        }
    }

    function parseRegistry(text) {
        var ids = [];
        var re = /^ {8}"([a-z0-9-]+)": \{/gm;
        var match;
        while ((match = re.exec(text)) !== null) {
            if (ids.indexOf(match[1]) === -1) ids.push(match[1]);
        }
        registry = ids;
    }

    function recompute() {
        var version = (readView(versionView) || "").trim();
        if (version !== "") shellVersion = version;
        var faceText = readView(faceBaseView);
        resolverPresent = faceText.indexOf("styleResolverVersion") !== -1 || faceText.indexOf("BarStyleResolver") !== -1 || faceText.indexOf("moduleStyle(") !== -1;
        previewPresent = faceText.indexOf("previewState") !== -1 || readView(previewWidgetView).indexOf("previewState") !== -1;
        providerPresent = readView(providerView).indexOf("studio_appearance") !== -1 || readView(providerView).indexOf("\"studio\"") !== -1;
        if (manifest) {
            capabilities = Capabilities.evaluate(manifest, {
                shellVersion: shellVersion,
                registry: registry,
                features: { barStyleResolver: resolverPresent ? 1 : 0, previewState: previewPresent ? 1 : 0 }
            });
        }
        if (selectedModule !== "" && capabilities.modules && capabilities.modules[selectedModule]) {
            // keep selection
        } else if (capabilities.modules) {
            var keys = Object.keys(capabilities.modules);
            if (keys.length > 0) selectedModule = keys.indexOf("sysmon") !== -1 ? "sysmon" : keys[0];
        }
    }

    function barModules() {
        var bar = settings.bar;
        if (!bar || !bar.modules) return ["sysmon", "kb", "wifi", "bt", "vol", "bat"];
        var out = [];
        ["left", "center", "right"].forEach(function (zone) {
            var list = bar.modules[zone] || [];
            for (var i = 0; i < list.length; i++) {
                var entry = list[i];
                if (Array.isArray(entry)) {
                    for (var j = 0; j < entry.length; j++) if (out.indexOf(entry[j]) === -1) out.push(entry[j]);
                } else if (out.indexOf(entry) === -1) out.push(entry);
            }
        });
        return out;
    }

    function styleFor(moduleId) {
        var base = (settings.bar && settings.bar.moduleStyles && settings.bar.moduleStyles[moduleId])
            ? JSON.parse(JSON.stringify(settings.bar.moduleStyles[moduleId])) : {};
        var d = draft[moduleId] || {};
        Object.keys(d).forEach(function (role) {
            if (d[role] === null) delete base[role];
            else base[role] = d[role];
        });
        return base;
    }

    function modules() {
        if (!capabilities.modules) return [];
        var order = ["sysmon", "kb", "wifi", "bt", "vol", "bat", "workspaces", "media", "timedate", "weather", "tray", "vis", "left", "focus", "info"];
        var out = [];
        for (var i = 0; i < order.length; i++) {
            if (capabilities.modules[order[i]]) out.push(capabilities.modules[order[i]]);
        }
        var keys = Object.keys(capabilities.modules);
        for (var j = 0; j < keys.length; j++) {
            if (order.indexOf(keys[j]) === -1) out.push(capabilities.modules[keys[j]]);
        }
        return out;
    }

    function statusLabel(status) {
        var labels = { unavailable: "Unavailable", none: "No styling", partial: "Partially supported", full: "Supported", detected: "Detected" };
        return labels[status] || status;
    }

    function moduleInfo(id) {
        return capabilities.modules ? capabilities.modules[id] : null;
    }

    function roleValue(moduleId, role) {
        if (draft[moduleId] && Object.prototype.hasOwnProperty.call(draft[moduleId], role)) {
            var drafted = draft[moduleId][role];
            return drafted === null ? "" : drafted;
        }
        var styles = (settings.bar && settings.bar.moduleStyles) ? settings.bar.moduleStyles : {};
        if (styles[moduleId] && styles[moduleId][role] !== undefined) return styles[moduleId][role];
        return "";
    }

    function roleInherited(moduleId, role) {
        var styles = (settings.bar && settings.bar.moduleStyles) ? settings.bar.moduleStyles : {};
        return !(draft[moduleId] && Object.prototype.hasOwnProperty.call(draft[moduleId], role))
            && !(styles[moduleId] && styles[moduleId][role] !== undefined);
    }

    function setRole(moduleId, role, value) {
        if (value !== "" && !/^#[0-9A-Fa-f]{6}$/.test(value)) return;
        var next = JSON.parse(JSON.stringify(draft));
        if (!next[moduleId]) next[moduleId] = {};
        next[moduleId][role] = value === "" ? null : value;
        draft = next;
        updatePreviewPalette(moduleId);
    }

    function resetRole(moduleId, role) {
        setRole(moduleId, role, "");
    }

    function moduleDirty(moduleId) {
        return !!(draft[moduleId] && Object.keys(draft[moduleId]).length > 0);
    }

    function discardModule(moduleId) {
        var next = JSON.parse(JSON.stringify(draft));
        delete next[moduleId];
        draft = next;
        updatePreviewPalette(moduleId);
    }

    function globalValue(key) {
        if (Object.prototype.hasOwnProperty.call(globalDraft, key)) return globalDraft[key];
        if (key === "height") return settings.bar ? settings.bar.height : 40;
        if (key === "style") return settings.bar ? settings.bar.style : "fill";
        if (key === "pills") return settings.bar ? settings.bar.distinctPills : false;
        if (key === "radius") return settings.theme ? settings.theme.borderRadius : 8;
        if (key === "opacity") return settings.theme ? settings.theme.elementOpacity : 100;
        if (key === "blur") return settings.theme ? settings.theme.blurBackground : false;
        if (key === "blurStyle") return settings.theme ? settings.theme.blurStyle : "blur";
        return "";
    }

    function setGlobal(key, value) {
        var next = JSON.parse(JSON.stringify(globalDraft));
        next[key] = value;
        globalDraft = next;
    }

    function globalDirty() {
        return Object.keys(globalDraft).length > 0;
    }

    function discardGlobal() {
        globalDraft = ({});
    }

    function applyGlobal() {
        var desired = {};
        var num = function (value, min, max, fallback) {
            var n = Number(value);
            if (isNaN(n)) return fallback;
            return Math.max(min, Math.min(max, Math.round(n)));
        };
        if (globalDraft.height !== undefined) desired["bar.height"] = num(globalDraft.height, 24, 96, 40);
        if (globalDraft.radius !== undefined) desired["theme.borderRadius"] = num(globalDraft.radius, 0, 32, 8);
        if (globalDraft.opacity !== undefined) desired["theme.elementOpacity"] = num(globalDraft.opacity, 0, 100, 100);
        if (globalDraft.style !== undefined) desired["bar.style"] = globalDraft.style;
        if (globalDraft.pills !== undefined) desired["bar.distinctPills"] = !!globalDraft.pills;
        if (globalDraft.blur !== undefined) desired["theme.blurBackground"] = !!globalDraft.blur;
        if (globalDraft.blurStyle !== undefined) desired["theme.blurStyle"] = globalDraft.blurStyle;
        applyDesired(desired, "apply-global");
    }

    function scenarios(moduleId) {
        if (!previewPresent) return [];
        var info = moduleInfo(moduleId);
        return info ? info.previewStates : [];
    }

    function previewStateFor(moduleId, scenario) {
        if (moduleId === "wifi") {
            if (scenario === "connected") return { enabled: true, status: "Connected", ssid: "Home-WiFi", icon: "󰤨" };
            if (scenario === "weak") return { enabled: true, status: "Weak", ssid: "Home-WiFi", icon: "󰤪" };
            if (scenario === "disconnected") return { enabled: true, status: "Disconnected", ssid: "", icon: "󰤪" };
            if (scenario === "off") return { enabled: false, status: "Off", ssid: "", icon: "󰤮" };
        } else if (moduleId === "vol") {
            if (scenario === "muted") return { muted: true, volume: 0 };
            if (scenario === "low") return { muted: false, volume: 20 };
            if (scenario === "half") return { muted: false, volume: 50 };
            if (scenario === "max") return { muted: false, volume: 100 };
        } else if (moduleId === "bat") {
            if (scenario === "low") return { percent: 20, charging: false };
            if (scenario === "charging") return { percent: 45, charging: true };
            if (scenario === "full") return { percent: 100, charging: false };
            if (scenario === "critical") return { percent: 5, charging: false };
        } else if (moduleId === "kb") {
            if (scenario === "default") return { layout: "us" };
            if (scenario === "caps") return { layout: "US", capsLock: true };
            if (scenario === "num") return { layout: "US", numLock: true };
            if (scenario === "alt-layout") return { layout: "fr" };
        }
        return null;
    }

    function setScenario(moduleId, scenario) {
        previewScenario = scenario;
        previewState = previewStateFor(moduleId, scenario);
    }

    function clearScenario() {
        previewScenario = "";
        previewState = null;
        previewHovered = false;
        previewActive = false;
    }

    function setVariant(moduleId, variant) {
        var info = moduleInfo(moduleId);
        var key = info && info.styleKey ? info.styleKey : "";
        if (key === "") return;
        var desired = {};
        desired["bar." + key] = variant;
        applyDesired(desired, "apply-variant:" + moduleId);
    }

    function updatePreviewPalette(moduleId) {
        var paletteOverride = {};
        var roles = ["background", "foreground", "accent", "border", "hoverBackground", "hoverForeground", "activeBackground", "activeForeground"];
        for (var i = 0; i < roles.length; i++) {
            var v = roleValue(moduleId, roles[i]);
            if (v !== "") paletteOverride[roles[i]] = v;
        }
        previewPalette = paletteOverride;
    }

    function clearDraft() {
        draft = ({});
        previewPalette = ({});
    }

    function desiredFromDraft(moduleId) {
        var desired = {};
        var roles = ["background", "foreground", "accent", "border", "hoverBackground", "hoverForeground", "activeBackground", "activeForeground"];
        var styles = (settings.bar && settings.bar.moduleStyles) ? settings.bar.moduleStyles : {};
        var base = "bar.moduleStyles." + moduleId;
        var any = false;
        for (var i = 0; i < roles.length; i++) {
            var role = roles[i];
            var drafted = !!(draft[moduleId] && Object.prototype.hasOwnProperty.call(draft[moduleId], role));
            var value = roleValue(moduleId, role);
            if (drafted) {
                desired[base + "." + role] = value === "" ? { absent: true } : value;
                if (value !== "") any = true;
            } else if (value !== "") {
                any = true;
            }
        }
        if (!any && styles[moduleId]) desired[base] = { absent: true };
        var radius = roleValue(moduleId, "radius");
        if (radius !== "" && radius !== undefined) desired[base + ".radius"] = Number(radius);
        return desired;
    }

    function applyModule(moduleId) {
        var id = moduleId || selectedModule;
        var desired = desiredFromDraft(id);
        applyDesired(desired, "apply-module:" + id);
    }

    function applyDesired(desired, reason) {
        if (capabilities.readOnly) {
            lastError = capabilities.reason;
            lastOutcome = "blocked";
            return;
        }
        var plan = Transaction.plan(settings, desired);
        var summary = Transaction.summarizePlan(plan);
        lastPlanSummary = summary;
        if (summary.changed === 0) {
            lastOutcome = "no-change";
            return;
        }
        _pendingPlan = plan;
        _pendingReason = reason;
        _pendingExpected = "";
        _pendingSnapshotPath = "";
        _pendingSnapshotText = "";
        transactionState = "hashing";
        lastError = "";
        hashProc.command = [helperPath, "sha256", settingsPath];
        hashProc.running = true;
    }

    function _hashDone(code, text) {
        if (code !== 0) {
            transactionState = "idle";
            lastOutcome = "failed";
            lastError = "Could not read the configuration hash.";
            return;
        }
        _pendingExpected = text.trim();
        var snapshot = {
            schemaVersion: 1,
            id: "snap-" + Date.now(),
            createdAt: new Date().toISOString(),
            reason: _pendingReason,
            studioVersion: studioVersion,
            shellVersion: shellVersion,
            settingsHashBefore: _pendingExpected,
            managedPaths: _pendingPlan.managedPaths,
            before: _pendingPlan.before,
            after: _pendingPlan.after,
            settingsBefore: settings
        };
        _pendingSnapshotPath = snapshotsDir + "/" + snapshot.id + ".json";
        _pendingSnapshotText = JSON.stringify(snapshot, null, 2);
        transactionState = "snapshotting";
        snapshotProc.command = [helperPath, "write-private-sized", _pendingSnapshotPath];
        snapshotProc.running = true;
    }

    function _snapshotDone(code) {
        if (code !== 0) {
            transactionState = "idle";
            lastOutcome = "failed";
            lastError = "Snapshot could not be written; nothing was applied.";
            return;
        }
        var record = {
            schemaVersion: 1,
            createdAt: new Date().toISOString(),
            stage: "prepared",
            target: settingsPath,
            snapshotPath: _pendingSnapshotPath,
            expectedHash: _pendingExpected,
            reason: _pendingReason
        };
        transactionState = "journaling";
        journalProc.pendingText = JSON.stringify(record, null, 2) + "\n";
        journalProc.command = [helperPath, "write-private-sized", journalPath];
        journalProc.running = true;
    }

    function _journalDone(code) {
        if (code !== 0) {
            transactionState = "idle";
            lastOutcome = "failed";
            lastError = "Transaction journal could not be written; nothing was applied.";
            return;
        }
        var next = Transaction.applyPlan(settings, _pendingPlan);
        var text = JSON.stringify(next, null, 2) + "\n";
        transactionState = "writing";
        writeProc.pendingText = text;
        writeProc.command = [helperPath, "cas-write-sized", settingsPath, _pendingExpected];
        writeProc.running = true;
    }

    function _writeDone(code, text) {
        if (code === 3) {
            transactionState = "idle";
            lastOutcome = "conflict";
            lastError = "settings.json changed elsewhere. Nothing was written.";
            clearJournal();
            return;
        }
        if (code !== 0) {
            transactionState = "idle";
            lastOutcome = "failed";
            lastError = "The configuration could not be written.";
            return;
        }
        transactionState = "verifying";
        lastOutcome = "written";
        _verifyPending = true;
        settingsView.reload();
        pruneProc.command = [helperPath, "prune", snapshotsDir, "10"];
        pruneProc.running = true;
        verifyTimer.restart();
    }

    function _verifyNow() {
        if (!_verifyPending || !_pendingPlan) return;
        var result = Transaction.verify(settings, _pendingPlan);
        _verifyPending = false;
        transactionState = "idle";
        lastOutcome = result.ok ? "verified" : "written";
        if (!result.ok) lastError = "Written, but the read-back did not match the plan.";
        else clearJournal();
        if (_pendingReason.indexOf("apply-module:") === 0) {
            var moduleId = _pendingReason.split(":")[1];
            discardModule(moduleId);
        }
        if (_pendingReason === "apply-global") discardGlobal();
        refreshSnapshots();
    }

    function refreshSnapshots() {
        listProc.command = [helperPath, "list-snapshots", snapshotsDir];
        listProc.running = true;
    }

    function _libraryWriteCopy(text, sourcePath, rename) {
        var result = Validator.validate(text, { knownModules: registry });
        if (!result.ok) { libraryError = "Library file is invalid: " + Validator.errorText(result); return; }
        var baseName = result.theme.metadata.name;
        var newName = rename ? catProc.pendingName : ThemeLibrary.uniqueName(libraryNames(), baseName);
        var doc = rename ? ThemeLibrary.renameDocument(result.theme, newName)
                         : ThemeLibrary.duplicateDocument(result.theme, newName);
        var fileName = ThemeLibrary.fileName(newName, library.map(function (p) { return p.split("/").pop(); }));
        var path = themesDir + "/" + fileName;
        exportProc.pendingPurpose = "library-copy";
        exportProc.pendingText = JSON.stringify(doc, null, 2) + "\n";
        exportProc.command = [helperPath, "write-sized", path];
        exportProc.running = true;
        libraryBusy = "copy";
        exportProc.pendingDelete = rename ? sourcePath : "";
        exportProc.pendingNewPath = path;
    }

    function refreshLibrary() {
        listProc.pendingPurpose = "library";
        listProc.command = [helperPath, "list-files", themesDir, ".sstudio.json"];
        listProc.running = true;
    }

    function _loadLibraryPaths(text) {
        var paths = text.split("\n").filter(function (p) { return p.trim() !== ""; });
        library = paths;
    }

    function libraryNames() {
        return library.map(function (p) {
            var name = p.split("/").pop().replace(/\.sstudio\.json$/, "");
            return name;
        });
    }

    function saveTheme(name, includePalette) {
        var problem = ThemeLibrary.validateName(name);
        if (problem !== "") { libraryError = problem; return; }
        var existing = libraryNames();
        var finalName = ThemeLibrary.uniqueName(existing, name);
        var doc = ThemeLibrary.buildDocument(settings, finalName, includePalette, shellVersion);
        var check = Validator.validate(JSON.stringify(doc), { knownModules: registry });
        if (!check.ok) { libraryError = Validator.errorText(check); return; }
        var fileName = ThemeLibrary.fileName(finalName, library.map(function (p) { return p.split("/").pop(); }));
        var path = themesDir + "/" + fileName;
        exportProc.pendingPurpose = "library-save";
        exportProc.pendingDelete = "";
        exportProc.pendingNewPath = path;
        exportProc.pendingText = JSON.stringify(doc, null, 2) + "\n";
        exportProc.command = [helperPath, "write-sized", path];
        exportProc.running = true;
        libraryBusy = "save";
    }

    function libraryApply(path) {
        catProc.pendingPurpose = "library-apply";
        catProc.command = ["cat", path];
        catProc.running = true;
    }

    function _libraryApplyText(text) {
        var result = Validator.validate(text, { knownModules: registry });
        if (!result.ok) { libraryError = "Cannot apply: " + Validator.errorText(result); return; }
        applyDesired(_desiredFromTheme(result.theme, false), "apply-theme:" + result.theme.metadata.name);
    }

    function libraryOpen(path) {
        importPath = path;
        importTheme();
    }

    function libraryDuplicate(path) {
        catProc.pendingPurpose = "library-duplicate";
        catProc.pendingPath = path;
        catProc.command = ["cat", path];
        catProc.running = true;
    }

    function libraryRename(path, newName) {
        var problem = ThemeLibrary.validateName(newName);
        if (problem !== "") { libraryError = problem; return; }
        catProc.pendingPurpose = "library-rename";
        catProc.pendingPath = path;
        catProc.pendingName = newName;
        catProc.command = ["cat", path];
        catProc.running = true;
    }

    function libraryDelete(path) {
        removeProc.pendingPurpose = "library-delete";
        removeProc.command = [helperPath, "remove", path];
        removeProc.running = true;
    }

    function _afterLibraryWrite(path, deletePath) {
        if (deletePath) {
            removeProc.pendingPurpose = "library-replace";
            removeProc.command = [helperPath, "remove", deletePath];
            removeProc.running = true;
        }
        libraryBusy = "";
        importPath = path;
        refreshLibrary();
        catProc.pendingPurpose = "library-refresh-open";
        catProc.command = ["cat", path];
        catProc.running = true;
    }

    function clearJournal() {
        journal = null;
        interrupted = false;
        removeProc.command = [helperPath, "remove", journalPath];
        removeProc.running = true;
    }

    function recoverInterrupted() {
        if (!journal || !journal.snapshotPath) {
            lastOutcome = "failed";
            lastError = "No interrupted transaction snapshot is available.";
            return;
        }
        catProc.pendingPurpose = "recover-snapshot";
        catProc.command = ["cat", journal.snapshotPath];
        catProc.running = true;
    }

    function _recoverWithSnapshot(text) {
        try {
            var snapshot = JSON.parse(text);
            var plan = Transaction.restorePlan(snapshot, settings);
            if (plan.conflicts.length > 0) {
                lastOutcome = "conflict";
                lastError = "Recovery blocked: " + plan.conflicts.length + " path(s) changed since the snapshot.";
                return;
            }
            applyDesired(plan.desired, "recover-interrupted");
        } catch (e) {
            lastOutcome = "failed";
            lastError = "Snapshot is unreadable: " + e.message;
        }
    }

    function revertLast() {
        if (!settingsReady) return;
        listProc.pendingPurpose = "revert";
        listProc.command = [helperPath, "list-snapshots", snapshotsDir];
        listProc.running = true;
    }

    function _revertWithList(text) {
        var paths = text.split("\n").filter(function (p) { return p.trim() !== ""; });
        if (paths.length === 0) {
            lastOutcome = "failed";
            lastError = "No snapshot is available.";
            return;
        }
        catProc.pendingPurpose = "revert-snapshot";
        catProc.command = ["cat", paths[0]];
        catProc.running = true;
    }

    function _revertWithSnapshot(text) {
        try {
            var snapshot = JSON.parse(text);
            var plan = Transaction.restorePlan(snapshot, settings);
            if (plan.conflicts.length > 0) {
                lastOutcome = "conflict";
                lastError = "Restore blocked: " + plan.conflicts.length + " path(s) changed since that snapshot.";
                return;
            }
            applyDesired(plan.desired, "revert");
        } catch (e) {
            lastOutcome = "failed";
            lastError = "Snapshot is unreadable: " + e.message;
        }
    }

    function importTheme() {
        if (importPath === "") {
            importStatus = "Enter a path to a .sstudio.json file.";
            return;
        }
        importStatus = "Reading…";
        catProc.pendingPurpose = "import-theme";
        catProc.command = ["cat", importPath];
        catProc.running = true;
    }

    function _importText(text) {
        var result = Validator.validate(text, { knownModules: registry });
        importLegacy = result.legacy;
        if (!result.ok) {
            importedTheme = null;
            importStatus = "Rejected:\n" + Validator.errorText(result);
            return;
        }
        importedTheme = result.theme;
        importStatus = "Valid theme: " + result.theme.metadata.name
            + (result.warnings.length ? "\n" + result.warnings.length + " warning(s)" : "")
            + (result.legacy ? "\nLegacy palette-only theme." : "");
    }

    function _desiredFromTheme(theme, includePalette) {
        var desired = {};
        if (theme.bar && theme.bar.global) {
            if (theme.bar.global.height !== undefined) desired["bar.height"] = theme.bar.global.height;
            if (theme.bar.global.style !== undefined) desired["bar.style"] = theme.bar.global.style;
            if (theme.bar.global.distinctPills !== undefined) desired["bar.distinctPills"] = theme.bar.global.distinctPills;
        }
        if (theme.theme) {
            if (theme.theme.radius !== undefined) desired["theme.borderRadius"] = theme.theme.radius;
            if (theme.theme.elementOpacity !== undefined) desired["theme.elementOpacity"] = theme.theme.elementOpacity;
            if (theme.theme.blurBackground !== undefined) desired["theme.blurBackground"] = theme.theme.blurBackground;
            if (theme.theme.blurStyle !== undefined) desired["theme.blurStyle"] = theme.theme.blurStyle;
        }
        if (theme.bar && theme.bar.modules) {
            var ids = Object.keys(theme.bar.modules);
            for (var i = 0; i < ids.length; i++) {
                var roles = Object.keys(theme.bar.modules[ids[i]]);
                for (var r = 0; r < roles.length; r++) {
                    desired["bar.moduleStyles." + ids[i] + "." + roles[r]] = theme.bar.modules[ids[i]][roles[r]];
                }
            }
        }
        if (theme.bar && theme.bar.groups) {
            var groups = Object.keys(theme.bar.groups);
            for (var g = 0; g < groups.length; g++) desired["bar.groupColors." + groups[g]] = theme.bar.groups[groups[g]];
        }
        if (includePalette && theme.palette && theme.palette.colors) {
            var colors = Object.keys(theme.palette.colors);
            for (var c = 0; c < colors.length; c++) desired["theme.colors." + colors[c]] = theme.palette.colors[colors[c]];
        }
        return desired;
    }

    function applyImported(includePalette) {
        if (!importedTheme) {
            importStatus = "Nothing to apply.";
            return;
        }
        applyDesired(_desiredFromTheme(importedTheme, includePalette), "apply-theme:" + importedTheme.metadata.name);
    }

    function resetDefaults() {
        var desired = {
            "bar.height": 40,
            "bar.style": "fill",
            "bar.distinctPills": false,
            "theme.borderRadius": 8,
            "theme.elementOpacity": 100,
            "theme.blurBackground": false,
            "theme.blurStyle": "blur",
            "bar.moduleStyles": { absent: true },
            "bar.groupColors": { absent: true }
        };
        applyDesired(desired, "reset-defaults");
    }

    function exportTheme(path, includePalette) {
        if (path === "") {
            importStatus = "Enter an export path.";
            return;
        }
        var doc = {
            schemaVersion: 1,
            kind: "serpantinum-studio-theme",
            metadata: { name: "Studio export", createdWith: "serpantinum-studio/" + studioVersion },
            compatibility: { minShellVersion: shellVersion, testedShellVersions: [shellVersion] },
            bar: { scope: "global", global: {}, modules: {} },
            theme: {}
        };
        if (settings.bar) {
            if (settings.bar.height !== undefined) doc.bar.global.height = settings.bar.height;
            if (settings.bar.style !== undefined) doc.bar.global.style = settings.bar.style;
            if (settings.bar.distinctPills !== undefined) doc.bar.global.distinctPills = settings.bar.distinctPills;
            if (settings.bar.moduleStyles) doc.bar.modules = settings.bar.moduleStyles;
            if (settings.bar.groupColors) doc.bar.groups = settings.bar.groupColors;
        }
        if (settings.theme) {
            if (settings.theme.borderRadius !== undefined) doc.theme.radius = settings.theme.borderRadius;
            if (settings.theme.elementOpacity !== undefined) doc.theme.elementOpacity = settings.theme.elementOpacity;
            if (settings.theme.blurBackground !== undefined) doc.theme.blurBackground = settings.theme.blurBackground;
            if (settings.theme.blurStyle !== undefined) doc.theme.blurStyle = settings.theme.blurStyle;
            if (includePalette && settings.theme.colors) doc.palette = { apply: false, colors: settings.theme.colors };
        }
        var check = Validator.validate(JSON.stringify(doc));
        if (!check.ok) {
            importStatus = "Export refused: " + Validator.errorText(check);
            return;
        }
        exportProc.pendingText = JSON.stringify(doc, null, 2) + "\n";
        exportProc.command = [helperPath, "write-sized", path];
        exportProc.running = true;
        importStatus = "Exported to " + path;
    }

    FileView {
        id: journalView
        path: backend.journalPath
        watchChanges: true
        onFileChanged: reload()
        onLoaded: {
            var text = backend.readView(journalView);
            if (text.trim() === "") return;
            try {
                backend.journal = JSON.parse(text);
                backend.interrupted = true;
            } catch (e) {
                backend.lastError = "Transaction journal is unreadable: " + e.message;
            }
        }
    }

    Process {
        id: journalProc
        stdinEnabled: true
        property string pendingText: ""
        onStarted: if (pendingText !== "") write(Format.utf8Length(pendingText) + "\n" + pendingText)
        onExited: function (code, status) { backend._journalDone(code); }
    }

    Process {
        id: removeProc
        property string pendingPurpose: ""
        onExited: function (code, status) {
            if (code !== 0) return;
            if (pendingPurpose === "library-delete" || pendingPurpose === "library-replace") {
                backend.refreshLibrary();
            }
            pendingPurpose = "";
        }
    }

    Component.onCompleted: {
        reload();
        refreshSnapshots();
        refreshLibrary();
    }

    FileView {
        id: settingsView
        path: backend.settingsPath
        watchChanges: true
        onFileChanged: reload()
        onLoaded: backend.parseSettings(backend.readView(settingsView))
    }

    FileView {
        id: versionView
        path: backend.shellRoot + "/version.txt"
        onLoaded: backend.recompute()
    }

    FileView {
        id: registryView
        path: backend.shellRoot + "/quickshell/bar/BarModuleRegistry.qml"
        onLoaded: { backend.parseRegistry(backend.readView(registryView)); backend.recompute(); }
    }

    FileView {
        id: faceBaseView
        path: backend.shellRoot + "/quickshell/bar/BarFaceBase.qml"
        onLoaded: backend.recompute()
    }

    FileView {
        id: previewWidgetView
        path: backend.shellRoot + "/quickshell/guide/bar/modules/BarPreviewWidget.qml"
        onLoaded: backend.recompute()
    }

    FileView {
        id: providerView
        path: backend.providerPath
        onLoaded: backend.recompute()
    }

    FileView {
        id: manifestView
        path: backend.manifestPath
        onLoaded: {
            var text = backend.readView(manifestView);
            try {
                backend.manifest = JSON.parse(text);
                backend.recompute();
            } catch (e) {
                backend.capabilities = { modules: {}, globals: {}, readOnly: true, reason: "Capability manifest is invalid: " + e.message };
            }
        }
    }

    Process {
        id: hashProc
        stdout: StdioCollector { id: hashOut }
        onExited: function (code, status) { backend._hashDone(code, hashOut.text); }
    }

    Process {
        id: snapshotProc
        stdinEnabled: true
        onStarted: if (backend._pendingSnapshotText !== "") write(Format.utf8Length(backend._pendingSnapshotText) + "\n" + backend._pendingSnapshotText)
        onExited: function (code, status) { backend._snapshotDone(code); }
    }

    Process {
        id: writeProc
        stdinEnabled: true
        property string pendingText: ""
        onStarted: if (pendingText !== "") write(Format.utf8Length(pendingText) + "\n" + pendingText)
        onExited: function (code, status) { backend._writeDone(code, ""); }
    }

    Process {
        id: pruneProc
    }

    Process {
        id: listProc
        stdout: StdioCollector { id: listOut }
        property string pendingPurpose: ""
        onExited: function (code, status) {
            if (code !== 0) return;
            if (pendingPurpose === "revert") backend._revertWithList(listOut.text);
            else if (pendingPurpose === "library") backend._loadLibraryPaths(listOut.text);
            else {
                backend.snapshots = listOut.text.split("\n").filter(function (p) { return p.trim() !== ""; });
            }
            pendingPurpose = "";
        }
    }

    Process {
        id: catProc
        stdout: StdioCollector { id: catOut }
        property string pendingPurpose: ""
        property string pendingPath: ""
        property string pendingName: ""
        onExited: function (code, status) {
            if (code !== 0) {
                backend.lastError = "File could not be read.";
                backend.importStatus = "File could not be read.";
                return;
            }
            if (pendingPurpose === "revert-snapshot") backend._revertWithSnapshot(catOut.text);
            else if (pendingPurpose === "recover-snapshot") backend._recoverWithSnapshot(catOut.text);
            else if (pendingPurpose === "import-theme") backend._importText(catOut.text);
            else if (pendingPurpose === "library-apply") backend._libraryApplyText(catOut.text);
            else if (pendingPurpose === "library-duplicate") backend._libraryWriteCopy(catOut.text, pendingPath, false);
            else if (pendingPurpose === "library-rename") backend._libraryWriteCopy(catOut.text, pendingPath, true);
            pendingPurpose = "";
        }
    }

    Process {
        id: exportProc
        stdinEnabled: true
        property string pendingText: ""
        property string pendingPurpose: ""
        property string pendingDelete: ""
        property string pendingNewPath: ""
        onStarted: if (pendingText !== "") write(Format.utf8Length(pendingText) + "\n" + pendingText)
        onExited: function (code, status) {
            if (code !== 0) {
                backend.importStatus = "Write failed.";
                backend.libraryError = "Write failed.";
                backend.libraryBusy = "";
                return;
            }
            if (pendingPurpose.indexOf("library") === 0 && pendingNewPath !== "") {
                var path = pendingNewPath, del = pendingDelete;
                pendingPurpose = ""; pendingDelete = ""; pendingNewPath = "";
                backend._afterLibraryWrite(path, del);
            } else {
                pendingPurpose = "";
            }
        }
    }

    Timer {
        id: verifyTimer
        interval: 400
        repeat: false
        onTriggered: backend._verifyNow()
    }
}

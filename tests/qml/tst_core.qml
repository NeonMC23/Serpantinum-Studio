import QtQuick
import QtTest
import "../../qml/core/Format.js" as F
import "../../qml/core/Validator.js" as V
import "../../qml/core/Capabilities.js" as C
import "../../qml/core/Transaction.js" as T
import "../../qml/core/ThemeLibrary.js" as L

TestCase {
    name: "Core"

    function test_format_colors() {
        verify(F.isHexColor("#AABBCC"));
        verify(F.isHexColor("#AABBCCDD"));
        verify(!F.isHexColor("red"));
        verify(!F.isHexColor("#ABC"));
        compare(F.utf8Length("abc"), 3);
        compare(F.utf8Length("\u00e9"), 2);
        verify(F.contrastRatio("#000000", "#FFFFFF") > 20);
        compare(F.readableOn("#000000", "#111111", "#EEEEEE"), "#EEEEEE");
    }

    function test_valid_minimal_theme() {
        var text = JSON.stringify({
            schemaVersion: 1,
            kind: "serpantinum-studio-theme",
            metadata: { name: "Minimal" },
            bar: { modules: { kb: { background: "#112233" } } }
        });
        var r = V.validate(text);
        verify(r.ok, V.errorText(r));
        compare(r.theme.metadata.name, "Minimal");
        verify(!r.legacy);
    }

    function test_valid_palette_only() {
        var palette = {};
        for (var i = 0; i < V.PALETTE.length; i++) palette[V.PALETTE[i]] = "#102030";
        var text = JSON.stringify({
            schemaVersion: 1, kind: "serpantinum-studio-theme",
            metadata: { name: "Palette" }, palette: { apply: false, colors: palette }
        });
        var r = V.validate(text);
        verify(r.ok, V.errorText(r));
    }

    function test_legacy_palette() {
        var r = V.validate(JSON.stringify({ name: "Dracula", colors: { base: "#282a36", text: "#f8f8f2" } }));
        verify(r.ok);
        verify(r.legacy);
        compare(r.theme.metadata.name, "Dracula");
        verify(r.warnings.length > 0);
    }

    function test_unknown_key_rejected() {
        var r = V.validate(JSON.stringify({
            schemaVersion: 1, kind: "serpantinum-studio-theme",
            metadata: { name: "x" },
            bar: { modules: { kb: { background: "#112233", script: "bad" } } }
        }));
        verify(!r.ok);
        compare(r.errors[0].path, "bar.modules.kb.script");
    }

    function test_bad_color_rejected() {
        var r = V.validate(JSON.stringify({
            schemaVersion: 1, kind: "serpantinum-studio-theme",
            metadata: { name: "x" }, bar: { modules: { kb: { background: "red" } } }
        }));
        verify(!r.ok);
    }

    function test_editor_only_palette_rejected() {
        var r = V.validate(JSON.stringify({
            schemaVersion: 1, kind: "serpantinum-studio-theme",
            metadata: { name: "x" }, palette: { colors: { lavender: "#AABBCC" } }
        }));
        verify(!r.ok);
    }

    function test_duplicate_keys_rejected() {
        var text = '{"schemaVersion":1,"kind":"serpantinum-studio-theme","metadata":{"name":"x","name":"y"},"bar":{}}';
        var r = V.validate(text);
        verify(!r.ok);
        verify(V.errorText(r).indexOf("duplicate") !== -1);
    }

    function test_oversized_rejected() {
        var big = "x".repeat(V.MAX_BYTES + 1);
        var r = V.validate(big);
        verify(!r.ok);
    }

    function test_wrong_version_rejected() {
        var r = V.validate(JSON.stringify({ schemaVersion: 2, kind: "serpantinum-studio-theme", metadata: { name: "x" }, bar: {} }));
        verify(!r.ok);
    }

    function test_unknown_module_warns() {
        var r = V.validate(JSON.stringify({
            schemaVersion: 1, kind: "serpantinum-studio-theme", metadata: { name: "x" },
            bar: { modules: { futuremod: { background: "#112233" } } }
        }));
        verify(r.ok);
        verify(r.warnings.length > 0);
    }

    function test_capabilities_old_shell() {
        var manifest = { shell: { min: "2.6.0", testedMinor: "2.6" }, modules: { kb: { status: "partial", roles: ["background"], requires: { barStyleResolver: 1 } } }, global: {} };
        var caps = C.evaluate(manifest, { shellVersion: "2.5.0", registry: ["kb"], features: {} });
        verify(caps.readOnly);
    }

    function test_capabilities_missing_resolver() {
        var manifest = { shell: { min: "2.6.0", testedMinor: "2.6" }, modules: { kb: { status: "partial", roles: ["background"], geometry: ["radius"], previewStates: ["caps"], requires: { barStyleResolver: 1, previewState: 1 } } }, global: {} };
        var caps = C.evaluate(manifest, { shellVersion: "2.6.0", registry: ["kb"], features: {} });
        verify(!caps.readOnly);
        compare(caps.modules.kb.roles.length, 0);
        compare(caps.modules.kb.status, "none");
    }

    function test_capabilities_features_present() {
        var manifest = { shell: { min: "2.6.0", testedMinor: "2.6" }, modules: { kb: { status: "partial", roles: ["background"], geometry: ["radius"], previewStates: ["caps"], requires: { barStyleResolver: 1, previewState: 1 } } }, global: {} };
        var caps = C.evaluate(manifest, { shellVersion: "2.6.3", registry: ["kb"], features: { barStyleResolver: 1, previewState: 1 } });
        verify(!caps.readOnly);
        compare(caps.modules.kb.roles.length, 1);
        compare(caps.modules.kb.previewStates.length, 1);
    }

    function test_capabilities_unknown_registry_module() {
        var manifest = { shell: { min: "2.6.0", testedMinor: "2.6" }, modules: {}, global: {} };
        var caps = C.evaluate(manifest, { shellVersion: "2.6.0", registry: ["futuremod"], features: {} });
        compare(caps.modules.futuremod.status, "detected");
        verify(caps.warnings.length > 0);
    }

    function test_transaction_plan_apply_verify() {
        var current = { bar: { height: 40, style: "fill" }, theme: { borderRadius: 8 } };
        var p = T.plan(current, { "bar.height": 44, "bar.moduleStyles.kb.background": "#112233" });
        var next = T.applyPlan(current, p);
        compare(next.bar.height, 44);
        compare(next.theme.borderRadius, 8);
        compare(next.bar.moduleStyles.kb.background, "#112233");
        verify(T.verify(next, p).ok);
        compare(current.bar.height, 40);
    }

    function test_transaction_absent_removal() {
        var current = { bar: { moduleStyles: { kb: { background: "#112233" } } } };
        var p = T.plan(current, { "bar.moduleStyles.kb": { absent: true } });
        var next = T.applyPlan(current, p);
        verify(next.bar.moduleStyles.kb === undefined);
        verify(T.verify(next, p).ok);
    }

    function test_library_names() {
        compare(L.uniqueName([], "Moss"), "Moss");
        compare(L.uniqueName(["Moss"], "Moss"), "Moss 2");
        compare(L.uniqueName(["Moss", "Moss 2"], "Moss"), "Moss 3");
        compare(L.slugify("Mossy Bar!"), "mossy-bar");
        compare(L.fileName("Moss", []), "moss.sstudio.json");
        compare(L.fileName("Moss", ["moss.sstudio.json"]), "moss-2.sstudio.json");
    }

    function test_library_document_roundtrip() {
        var settings = { bar: { height: 40, style: "fill", moduleStyles: { kb: { background: "#112233" } } }, theme: { borderRadius: 8 } };
        var doc = L.buildDocument(settings, "Test", false, "2.6.0");
        var r = V.validate(JSON.stringify(doc));
        verify(r.ok, V.errorText(r));
        compare(doc.bar.global.height, 40);
        compare(doc.bar.modules.kb.background, "#112233");
        verify(doc.palette === undefined);
        var renamed = L.renameDocument(doc, "Renamed");
        compare(renamed.metadata.name, "Renamed");
        compare(doc.metadata.name, "Test");
    }

    function test_library_name_validation() {
        compare(L.validateName(""), "Name is required.");
        verify(L.validateName("ok").length === 0);
        verify(L.validateName("bad\u0001").length > 0);
    }

    function test_transaction_restore_conflict() {
        var snapshot = {
            managedPaths: ["bar.height"],
            before: { "bar.height": 40 },
            after: { "bar.height": 44 }
        };
        var clean = T.restorePlan(snapshot, { bar: { height: 44 } });
        verify(clean.conflicts.length === 0);
        compare(clean.desired["bar.height"], 40);

        var edited = T.restorePlan(snapshot, { bar: { height: 50 } });
        compare(edited.conflicts.length, 1);
        compare(Object.keys(edited.desired).length, 0);
    }
}

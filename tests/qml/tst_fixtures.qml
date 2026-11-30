import QtQuick
import QtTest
import "../../qml/core/Validator.js" as V

TestCase {
    name: "Fixtures"

    function readFixture(name) {
        var xhr = new XMLHttpRequest();
        xhr.open("GET", Qt.resolvedUrl("../fixtures/themes/" + name), false);
        xhr.send();
        return xhr.responseText;
    }

    function test_valid_full_fixture() {
        var r = V.validate(readFixture("valid-full.sstudio.json"));
        verify(r.ok, V.errorText(r));
        compare(r.theme.bar.global.height, 42);
        compare(r.theme.metadata.name, "Full fixture");
    }

    function test_legacy_fixture() {
        var r = V.validate(readFixture("legacy.json"));
        verify(r.ok);
        verify(r.legacy);
        verify(r.theme.palette.colors.base !== undefined);
    }

    function test_invalid_script_fixture() {
        var r = V.validate(readFixture("invalid-script.json"));
        verify(!r.ok);
        verify(V.errorText(r).indexOf("script") !== -1);
    }

    function test_invalid_color_fixture() {
        verify(!V.validate(readFixture("invalid-color.json")).ok);
    }

    function test_future_version_fixture() {
        verify(!V.validate(readFixture("future-version.json")).ok);
    }

    function test_editor_only_fixture() {
        verify(!V.validate(readFixture("editor-only.json")).ok);
    }
}

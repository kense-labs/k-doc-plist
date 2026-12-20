import std;
import doc_plist from "..";

fn main() {
    var d = doc_plist::PlistDict { .. };
    let xml = "<dict><key>app</key><string>kense</string><key>port</key><integer>8080</integer><key>tls</key><true/></dict>";
    assert(doc_plist::parse_plist(xml, d) == 0 && d.count == 3);
    assert(d.items[0].val[..] == "kense" && d.items[1].val[..] == "8080" && d.items[2].val[..] == "true");

    let rc_dup = doc_plist::parse_plist("<dict><key>a</key><true/><key>a</key><false/></dict>", d);
    assert(rc_dup == 3 && doc_plist::plist_diagnostic(rc_dup) == "duplicate_key");
    assert(d.count == 3);

    var d2 = doc_plist::PlistDict { .. };
    assert(doc_plist::parse_plist("<dict><key>a</key><bad/></dict>", d2) == 2);
    print("E2E OK");
}

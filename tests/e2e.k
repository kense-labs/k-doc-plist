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

    // Whitespace, <false/>, syntax errors, unclosed tags, capacity & diagnostics
    assert(doc_plist::parse_plist(" <dict> <key>f</key> <false/> </dict> ", d2) == 0 && d2.items[0].val[..] == "false");
    assert(doc_plist::parse_plist("bad", d2) == 1);
    assert(doc_plist::parse_plist("<dict></dict>x", d2) == 1);
    assert(doc_plist::parse_plist("<dict><bad/></dict>", d2) == 2);
    assert(doc_plist::parse_plist("<dict><key>a</key><string>unclosed", d2) == 2);
    assert(doc_plist::parse_plist("<dict><key>a</key><integer></integer></dict>", d2) == 2);
    assert(doc_plist::parse_plist("<dict>", d2) == 1);
    assert(doc_plist::parse_plist("<dict><key>k0</key><true/><key>k1</key><true/><key>k2</key><true/><key>k3</key><true/><key>k4</key><true/><key>k5</key><true/><key>k6</key><true/><key>k7</key><true/><key>k8</key><true/><key>k9</key><true/><key>k10</key><true/><key>k11</key><true/><key>k12</key><true/><key>k13</key><true/><key>k14</key><true/><key>k15</key><true/><key>k16</key><true/></dict>", d2) == 4);
    assert(doc_plist::plist_diagnostic(0) == "ok");
    assert(doc_plist::plist_diagnostic(1) == "missing_dict_wrapper");
    assert(doc_plist::plist_diagnostic(2) == "invalid_key_or_value");
    assert(doc_plist::plist_diagnostic(4) == "capacity_exceeded");
    assert(doc_plist::has_key(d, "app") && !doc_plist::has_key(d, "missing"));
    var s_val = str("");
    assert(doc_plist::get_string(d, "app", s_val) && s_val == "kense");
    assert(!doc_plist::get_string(d, "port", s_val));
    var i_val: i64 = 0;
    assert(doc_plist::get_int(d, "port", i_val) && i_val == 8080);
    assert(!doc_plist::get_int(d, "app", i_val));
    var b_val = false;
    assert(doc_plist::get_bool(d, "tls", b_val) && b_val);
    assert(!doc_plist::get_bool(d, "app", b_val));
    var rendered = str("");
    doc_plist::format_plist(d, rendered);
    assert(rendered == xml);
    var roundtrip = doc_plist::PlistDict { .. };
    assert(doc_plist::parse_plist(rendered[..], roundtrip) == 0 && roundtrip.count == 3);
    print("E2E OK");
}

import std;
import doc_plist from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    for val_kind in 3 {
        for dup in 2 {
            for close_ok in 2 {
                for valid_val in 2 {
                    var s = str("<dict><key>k1</key>");
                    if valid_val == 0 {
                        s.append("<bogus/>");
                    } else if val_kind == 0 {
                        s.append("<string>hi</string>");
                    } else if val_kind == 1 {
                        s.append("<integer>42</integer>");
                    } else {
                        s.append("<true/>");
                    }
                    if dup == 1 {
                        s.append("<key>k1</key><false/>");
                    }
                    if close_ok == 1 {
                        s.append("</dict>");
                    }
                    let expected = valid_val == 1 && dup == 0 && close_ok == 1;
                    var d = doc_plist::PlistDict { .. };
                    let rc = doc_plist::parse_plist(s[..], d);
                    let actual = rc == 0;
                    let post = if expected { d.count == 1 && d.items[0].key[..] == "k1" } else { d.count == 0 && rc != 0 };
                    law(idx, expected, actual, post);
                    idx += 1;
                }
            }
        }
    }
}

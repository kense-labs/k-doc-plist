namespace doc_plist;

import std;
import .internal.doc_plist_core;

struct PlistItem {
    key:  u8[..31] = "",
    val:  u8[..63] = "",
    kind: i64      = 0,
}

struct PlistDict {
    items: PlistItem[16] = [PlistItem { .. }; 16],
    count: i64           = 0,
}

inline fn plist_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 {
        return "ok";
    }
    if rc == 1 {
        return "missing_dict_wrapper";
    }
    if rc == 2 {
        return "invalid_key_or_value";
    }
    if rc == 3 {
        return "duplicate_key";
    }
    return "capacity_exceeded";
}

inline fn find_key(d: PlistDict&, k: const u8[:]) -> i64 {
    for i in d.count {
        if d.items[(i) & 15].key[..] == k {
            return i;
        }
    }
    return -1;
}

inline fn has_key(d: PlistDict&, k: const u8[:]) -> bool {
    return find_key(d, k) >= 0;
}

inline fn get_string(d: PlistDict&, k: const u8[:], out: u8[>..]&) -> bool {
    out.clear();
    let idx = find_key(d, k);
    if idx < 0 || d.items[idx & 15].kind != 1 { return false; }
    out.append(d.items[idx & 15].val[..]);
    return true;
}

inline fn get_int(d: PlistDict&, k: const u8[:], out: i64&) -> bool {
    let idx = find_key(d, k);
    if idx < 0 || d.items[idx & 15].kind != 2 { return false; }
    let v, ok = parse_int(d.items[idx & 15].val[..]);
    if !ok { return false; }
    out = v;
    return true;
}

inline fn get_bool(d: PlistDict&, k: const u8[:], out: bool&) -> bool {
    let idx = find_key(d, k);
    if idx < 0 || d.items[idx & 15].kind != 3 { return false; }
    let s = d.items[idx & 15].val[..];
    if s == "true" { out = true; return true; }
    if s == "false" { out = false; return true; }
    return false;
}

fn format_plist(d: PlistDict&, out: u8[>..]&) {
    out.clear();
    out.append("<dict>");
    for i in d.count {
        let it = d.items[i & 15];
        out.append("<key>");
        out.append(it.key[..]);
        out.append("</key>");
        if it.kind == 1 {
            out.append("<string>");
            out.append(it.val[..]);
            out.append("</string>");
        } else if it.kind == 2 {
            out.append("<integer>");
            out.append(it.val[..]);
            out.append("</integer>");
        } else if it.kind == 3 {
            if it.val[..] == "true" { out.append("<true/>"); } else { out.append("<false/>"); }
        }
    }
    out.append("</dict>");
}

fn parse_plist(src: const u8[:], out: PlistDict&) -> i64 {
    var next = PlistDict { .. };
    var p: i64 = 0;
    doc_plist_core::skip_ws(src, p);
    if !starts_with(doc_plist_core::_k_sub(src[..], p, src.len), "<dict>") {
        return 1;
    }
    p += 6;
    while p < src.len {
        doc_plist_core::skip_ws(src, p);
        if starts_with(doc_plist_core::_k_sub(src[..], p, src.len), "</dict>") {
            p += 7;
            doc_plist_core::skip_ws(src, p);
            if p != src.len {
                return 1;
            }
            for i in next.count {
                out.items[i & 15] = next.items[i & 15];
            }
            out.count = next.count;
            return 0;
        }
        let ks, ke, ok_k = doc_plist_core::read_tag_content(src, p, "<key>", "</key>");
        if !ok_k || ke <= ks || ke - ks > 31 {
            return 2;
        }
        let key = doc_plist_core::_k_sub(src[..], ks, ke);
        let dup_idx = find_key(next, key);
        if dup_idx >= 0 {
            return 3;
        }
        doc_plist_core::skip_ws(src, p);
        var val:  u8[..63] = "";
        var kind: i64      = 0;
        if starts_with(doc_plist_core::_k_sub(src[..], p, src.len), "<string>") {
            let vs, ve, ok_v = doc_plist_core::read_tag_content(src, p, "<string>", "</string>");
            if !ok_v || ve - vs > 63 {
                return 2;
            }
            val = doc_plist_core::_k_sub(src[..], vs, ve);
            kind = 1;
        } else if starts_with(doc_plist_core::_k_sub(src[..], p, src.len), "<integer>") {
            let vs, ve, ok_v = doc_plist_core::read_tag_content(src, p, "<integer>", "</integer>");
            if !ok_v || ve <= vs || ve - vs > 63 {
                return 2;
            }
            val = doc_plist_core::_k_sub(src[..], vs, ve);
            kind = 2;
        } else if starts_with(doc_plist_core::_k_sub(src[..], p, src.len), "<true/>") {
            p += 7;
            val = "true";
            kind = 3;
        } else if starts_with(doc_plist_core::_k_sub(src[..], p, src.len), "<false/>") {
            p += 8;
            val = "false";
            kind = 3;
        } else {
            return 2;
        }
        if next.count >= 16 {
            return 4;
        }
        next.items[(next.count) & 15] = PlistItem { key: key, val: val[..], kind: kind };
        next.count += 1;
    }
    return 1;
}

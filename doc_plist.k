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

fn plist_diagnostic(rc: i64) -> const u8[:] {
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

fn find_key(d: PlistDict&, k: const u8[:]) -> i64 {
    for i in d.count {
        if d.items[(i) & 15].key[..] == k {
            return i;
        }
    }
    return -1;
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
            out = next;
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

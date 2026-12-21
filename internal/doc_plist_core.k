namespace doc_plist_core;

import std;

inline fn _k_sub(b: const u8[:], a: i64, c: i64) -> const u8[:] {
    let lo = if a < 0 { 0 } else if a > b.len { b.len } else { a };
    let hi = if c < lo { lo } else if c > b.len { b.len } else { c };
    return b[lo..hi];
}

inline fn _k_at(b: const u8[:], i: i64) -> u8 {
    return if i >= 0 && i < b.len { b[i] } else { 0 };
}

inline fn _k_find(s: const u8[:], n: const u8[:]) -> i64 {
    if n.len == 0 { return 0; }
    var i: i64 = 0;
    while i + n.len <= s.len {
        var ok = true;
        for j in n.len { if s[i + j] != n[j] { ok = false; break; } }
        if ok { return i; }
        i += 1;
    }
    return -1;
}
inline fn skip_ws(s: const u8[:], p: i64&) {
    while p < s.len && (_k_at(s[..], p) == 32 || _k_at(s[..], p) == 9 || _k_at(s[..], p) == 10 || _k_at(s[..], p) == 13) {
        p += 1;
    }
}

inline fn read_tag_content(s: const u8[:], p: i64&, open_tag: const u8[:], close_tag: const u8[:]) -> i64, i64, bool {
    skip_ws(s, p);
    if !starts_with(_k_sub(s[..], p, s.len), open_tag) {
        return 0, 0, false;
    }
    p += open_tag.len;
    let st = p;
    let rel = _k_find(_k_sub(s[..], p, s.len), close_tag);
    if rel < 0 {
        return 0, 0, false;
    }
    let en = p + rel;
    p = en + close_tag.len;
    return st, en, true;
}

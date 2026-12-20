namespace doc_plist_core;

import std;

fn skip_ws(s: const u8[:], p: i64&) {
    while p < s.len && (s[p] == 32 || s[p] == 9 || s[p] == 10 || s[p] == 13) {
        p += 1;
    }
}

fn read_tag_content(s: const u8[:], p: i64&, open_tag: const u8[:], close_tag: const u8[:]) -> i64, i64, bool {
    skip_ws(s, p);
    if !starts_with(s[p..], open_tag) {
        return 0, 0, false;
    }
    p += open_tag.len;
    let st = p;
    let rel = find(s[p..], close_tag);
    if rel < 0 {
        return 0, 0, false;
    }
    let en = p + rel;
    p = en + close_tag.len;
    return st, en, true;
}

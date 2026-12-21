namespace kv_version;
import std;
import .internal.version_log;
struct View { found: bool = false, created: i64 = 0, modified: i64 = 0, generation: i64 = 0, observed: i64 = 0 }
inline fn version_diagnostic(rc: i64) -> const u8[:] {
    if rc == 8 { return "future revision"; } if rc == 9 { return "history expired"; } return version_log::batch_diagnostic(rc);
}
// The floor gates access, but the complete history remains available to
// reconstruct the key's creation revision and write count since deletion.
fn read_version(log: const u8[:], key: const u8[:], at: i64, floor: i64, out: View&, value: u8[>..]&) -> i64 {
    if key.len == 0 || key.len > 4096 || at < 0 || floor < 0 { return 1; }
    if at < floor { return 9; }
    var state = version_log::Recovery { .. }; var rows: version_log::Row[>..] = [];
    let rc = version_log::replay(log, rows, state); if rc != 0 { return rc; }
    if state.torn { return 4; } if at > state.latest { return 8; }
    var draft = View { .. }; var start = 0; var end = 0; let klen = key.len;
    for r in rows {
        if r.revision > at { break; } draft.observed = r.revision;
        if r.value - r.key != klen || log[r.key..r.value] != key { continue; }
        draft.modified = r.revision;
        if r.deleted { draft.found = false; draft.created = 0; draft.generation = 0; continue; }
        if !draft.found { draft.created = r.revision; }
        draft.found = true; draft.generation += 1; start = r.value; end = r.end;
    }
    out = draft; value.clear(); if draft.found { value.append(log[start..end]); } return 0;
}
// Enumerate a single key's changes in (after,through], newest first.
fn history(log: const u8[:], key: const u8[:], after: i64, through: i64, limit: i64, out: version_log::Row[>..]&) -> i64 {
    if key.len == 0 || key.len > 4096 || after < 0 || through < after || limit <= 0 || limit > 65536 { return 1; }
    var state = version_log::Recovery { .. }; var rows: version_log::Row[>..] = [];
    let rc = version_log::replay(log, rows, state); if rc != 0 { return rc; } if state.torn { return 4; } if through > state.latest { return 8; }
    let klen = key.len;
    out.clear(); for i in rows.len {
        let r = rows[rows.len - i - 1]; if r.revision <= after || out.len == limit { break; }
        if r.revision <= through && r.value - r.key == klen && log[r.key..r.value] == key { out.push(r); }
    }
    return 0;
}

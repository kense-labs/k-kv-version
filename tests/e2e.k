import std;
import kv_version from "..";
import os;
fn fixture() -> u8[>..] {
    let path = str("kv-", random_seed()); var log = str(""); var ops = str("");
    assert(version_log::add_op(ops, "ns/b", "old", false) == 0);
    assert(version_log::add_op(ops, "ns/a", "", false) == 0);
    assert(version_log::add_op(ops, "ns2/x", "other", false) == 0);
    assert(version_log::commit_file(path, log, 0, 2, ops) == 0);
    let before = str(log); ops.clear();
    assert(version_log::add_op(ops, "ns/b", "new", false) == 0);
    assert(version_log::add_op(ops, "ns/a", "", true) == 0);
    let valid = str(ops); assert(version_log::add_op(ops, "ns/a", "again", false) == 0);
    assert(version_log::commit_file(path, log, 2, 5, ops) == 6 && log[..] == before[..]);
    var disk = str(""); assert(read_file(path, disk) && disk[..] == before[..]);
    assert(version_log::commit_file(path, log, 2, 5, valid) == 0);
    var rows: version_log::Row[>..] = []; assert(version_log::range_at(log, 2, "ns/", "ns0", rows) == 0 && rows.len == 2);
    assert(log[rows[0].key..rows[0].value] == "ns/a" && rows[0].end == rows[0].value && log[rows[1].value..rows[1].end] == "old");
    assert(version_log::range_at(log, 5, "ns/", "ns0", rows) == 0 && rows.len == 1 && log[rows[0].value..rows[0].end] == "new");
    assert(version_log::range_at(log, 5, "z", "", rows) == 0 && rows.len == 0);
    assert(write_file(path, log[..log.len - 1])); disk.clear(); assert(read_file(path, disk) && delete_file(path));
    var state = version_log::Recovery { .. }; assert(version_log::replay(disk, rows, state) == 0 && state.torn && state.latest == 2 && rows.len == 3 && state.valid == before.len);
    assert(version_log::commit_batch(disk, 2, 5, valid) == 4);
    var recovered = str(disk[..state.valid]); assert(version_log::commit_batch(recovered, 2, 5, valid) == 0 && recovered[..] == log[..]); return recovered;
}
fn main() {
    var log = fixture(); var view = kv_version::View { .. }; var val = str("old");
    assert(kv_version::read_version(log, "ns/a", 2, 0, view, val) == 0 && view.found && val.len == 0 && view.created == 2);
    assert(kv_version::read_version(log, "ns/a", 5, 0, view, val) == 0 && !view.found && view.modified == 5 && view.generation == 0);
    assert(kv_version::read_version(log, "ns/b", 5, 3, view, val) == 0 && val[..] == "new" && view.created == 2 && view.generation == 2);
    assert(kv_version::read_version(log, "ns/b", 2, 3, view, val) == 9 && val[..] == "new" && view.generation == 2);
    assert(kv_version::read_version(log, "ns/b", 6, 3, view, val) == 8 && view.modified == 5);
    var ops = str(""); assert(version_log::add_op(ops, "ns/a", "again", false) == 0 && version_log::commit_batch(log, 5, 7, ops) == 0);
    assert(kv_version::read_version(log, "ns/a", 7, 7, view, val) == 0 && view.created == 7 && view.generation == 1);
    var out: version_log::Row[>..] = [];
    assert(kv_version::history(log, "ns/a", 0, 7, 2, out) == 0 && out.len == 2 && out[0].revision == 7 && out[1].deleted);
    assert(kv_version::history(log, "ns/a", 2, 5, 2, out) == 0 && out.len == 1 && out[0].deleted);
    assert(kv_version::history(log, "ns/a", 5, 4, 2, out) == 1 && out.len == 1);
    for rc in 10 { assert(kv_version::version_diagnostic(rc).len > 0); }
    assert(kv_version::version_diagnostic(9) == "history expired"); print("E2E OK");
}

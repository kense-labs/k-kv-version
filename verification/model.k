import std;
import kv_version from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    var k = 0;
    for mask in 16 {
        var log = str("");
        for i in 4 {
            var ops = str(""); let deleted = (mask & (1 << i)) != 0;
            let data = if deleted { str("") } else { str(i + 1) }; assert(version_log::add_op(ops, "a", data, deleted) == 0);
            assert(version_log::add_op(ops, "b", "", false) == 0);
            assert(version_log::commit_batch(log, 2 * i, 2 * i + 2, ops) == 0);
        }
        for t in 11 { for floor in [0, 3, 8] { for key in ["a", "b", "z"] {
            let at = t - 1; let code = if at < 0 { 1 } else if at < floor { 9 } else if at > 8 { 8 } else { 0 };
            var out = kv_version::View { true, 1, 3, 2, 4 }; var value = str("before");
            let rc = kv_version::read_version(log, key, at, floor, out, value);
            var post = out.found && out.created == 1 && out.modified == 3 && out.generation == 2 && out.observed == 4 && value[..] == "before";
            if code == 0 {
                let n = at / 2; var count = 0;
                if key == "b" { count = n; }
                if key == "a" { for j in n { if (mask & (1 << (n - 1 - j))) != 0 { break; } count += 1; } }
                let born = if count == 0 { 0 } else { 2 * (n - count + 1) }; let last = if key == "z" { 0 } else { 2 * n };
                let text = if count > 0 && key == "a" { str(n) } else { str("") };
                post = out.found == (count > 0) && out.created == born && out.modified == last && out.generation == count && out.observed == 2 * n && value[..] == text[..];
            }
            law(k, code == 0, rc == 0, rc == code && post); k += 1;
        } } }
    }
}

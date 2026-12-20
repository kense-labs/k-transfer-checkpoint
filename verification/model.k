import std;
import transfer_checkpoint from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    let offs = [0, 32, 64, 100, 101];
    for oi in 5 {
        for tamper in 2 {
            var cp = transfer_checkpoint::create_checkpoint(42, 100, offs[oi], 64, 0x77);
            if tamper == 1 { cp.seal ^= 4; }
            let r = transfer_checkpoint::resume_from(cp);
            let aligned = offs[oi] == 100 || (offs[oi] % 64 == 0);
            let exp = offs[oi] <= 100 && aligned && tamper == 0;
            let post = if exp {
                r.rc == 0 && r.next_offset == offs[oi] && r.remaining_bytes == 100 - offs[oi] && r.completed == (offs[oi] == 100)
            } else {
                r.rc != 0 && !r.completed
            };
            law(idx, exp, r.ok, post);
            idx += 1;
        }
    }
}

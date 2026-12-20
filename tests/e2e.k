import std;
import transfer_checkpoint from "..";

fn main() {
    // 01: valid aligned checkpoint and terminal unaligned EOF checkpoint
    let cp1 = transfer_checkpoint::create_checkpoint(9, 200, 128, 64, 0xabcd);
    let r1 = transfer_checkpoint::resume_from(cp1);
    assert(r1.ok && r1.next_offset == 128 && r1.remaining_bytes == 72 && !r1.completed);
    let cp2 = transfer_checkpoint::create_checkpoint(9, 200, 200, 64, 0xef01);
    let r2 = transfer_checkpoint::resume_from(cp2);
    assert(r2.ok && r2.completed && r2.remaining_bytes == 0);

    // 02: diagnostics for corrupted seal, unaligned mid-file offset, invalid bounds
    var bad = cp1;
    bad.seal ^= 1;
    let e1 = transfer_checkpoint::resume_from(bad);
    assert(!e1.ok && e1.rc == 3 && transfer_checkpoint::checkpoint_diagnostic(e1.rc) == "checkpoint_seal_corrupted");
    let unal = transfer_checkpoint::create_checkpoint(9, 200, 50, 64, 0x1);
    let e2 = transfer_checkpoint::resume_from(unal);
    assert(!e2.ok && e2.rc == 2 && transfer_checkpoint::checkpoint_diagnostic(e2.rc) == "checkpoint_offset_unaligned");
    let oob = transfer_checkpoint::create_checkpoint(9, 200, 250, 64, 0x1);
    let e3 = transfer_checkpoint::resume_from(oob);
    assert(!e3.ok && e3.rc == 1 && transfer_checkpoint::checkpoint_diagnostic(e3.rc) == "invalid_checkpoint_bounds");

    // 03: zero-byte file checkpoint
    let cp0 = transfer_checkpoint::create_checkpoint(1, 0, 0, 64, 0);
    assert(transfer_checkpoint::resume_from(cp0).completed);
    // diagnostic coverage
    assert(transfer_checkpoint::checkpoint_diagnostic(0) == "ok");
    assert(transfer_checkpoint::checkpoint_diagnostic(1) == "invalid_checkpoint_bounds");
    assert(transfer_checkpoint::checkpoint_diagnostic(2) == "checkpoint_offset_unaligned");
    assert(transfer_checkpoint::checkpoint_diagnostic(3) == "checkpoint_seal_corrupted");
    assert(transfer_checkpoint::checkpoint_diagnostic(99) == "unknown_checkpoint_error");
    assert(transfer_checkpoint::checkpoint_diagnostic(-1) == "unknown_checkpoint_error");
    print("E2E OK");
}

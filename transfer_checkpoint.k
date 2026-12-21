namespace transfer_checkpoint;
import std;
import .internal.transfer_checkpoint_core;

struct Checkpoint {
    file_id:     u64 = 0,
    file_size:   i64 = 0,
    offset:      i64 = 0,
    chunk_sz:    i64 = 64,
    running_crc: u64 = 0,
    seal:        u64 = 0,
}

struct ResumePlan {
    ok:              bool = false,
    rc:              i64  = 0,
    next_offset:     i64  = 0,
    remaining_bytes: i64  = 0,
    completed:       bool = false,
}

inline fn checkpoint_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid_checkpoint_bounds"; }
    if rc == 2 { return "checkpoint_offset_unaligned"; }
    if rc == 3 { return "checkpoint_seal_corrupted"; }
    return "unknown_checkpoint_error";
}

inline fn create_checkpoint(file_id: u64, file_size: i64, offset: i64, chunk_sz: i64, running_crc: u64) -> Checkpoint {
    let s = transfer_checkpoint_core::seal_checkpoint(file_id, file_size, offset, chunk_sz, running_crc);
    return Checkpoint {
        file_id:     file_id,
        file_size:   file_size,
        offset:      offset,
        chunk_sz:    chunk_sz,
        running_crc: running_crc,
        seal:        s,
    };
}

inline fn resume_from(cp: Checkpoint) -> ResumePlan {
    if cp.file_id == 0 || cp.file_size < 0 || cp.chunk_sz < 1 || cp.offset < 0 || cp.offset > cp.file_size {
        return ResumePlan { ok: false, rc: 1, .. };
    }
    if cp.offset < cp.file_size && (cp.offset % cp.chunk_sz) != 0 {
        return ResumePlan { ok: false, rc: 2, .. };
    }
    let expected_seal = transfer_checkpoint_core::seal_checkpoint(cp.file_id, cp.file_size, cp.offset, cp.chunk_sz, cp.running_crc);
    let seal = cp.seal;
    if seal != expected_seal {
        return ResumePlan { ok: false, rc: 3, .. };
    }
    return ResumePlan {
        ok:              true,
        rc:              0,
        next_offset:     cp.offset,
        remaining_bytes: cp.file_size - cp.offset,
        completed:       cp.offset == cp.file_size,
    };
}

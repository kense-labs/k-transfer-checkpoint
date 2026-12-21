namespace transfer_checkpoint_core;
import std;

inline fn seal_checkpoint(file_id: u64, file_size: i64, offset: i64, chunk_sz: i64, running_crc: u64) -> u64 {
    var h: u64 = 1469598103934665603;
    h = (h ^ file_id) * 1099511628211;
    h = (h ^ (file_size as u64)) * 1099511628211;
    h = (h ^ (offset as u64)) * 1099511628211;
    h = (h ^ (chunk_sz as u64)) * 1099511628211;
    h = (h ^ running_crc) * 1099511628211;
    return h;
}

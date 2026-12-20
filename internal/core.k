namespace core;
import std;

fn pat_match(pat: const u8[:], val: const u8[:]) -> bool {
    if pat == "*" { return true; }
    return pat == val;
}

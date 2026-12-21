namespace identity_policy_core;
import std;

inline fn pat_match(pat: const u8[:], val: const u8[:]) -> bool {
    if pat == "*" { return true; }
    return pat == val;
}

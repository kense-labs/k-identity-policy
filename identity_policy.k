namespace identity_policy;
import std;
import .internal.identity_policy_core;

struct PolicyDecision {
    ok:              bool = false,
    rc:              i64  = 0,
    allowed:         bool = false,
    matched_permits: i64  = 0,
    matched_forbids: i64  = 0,
}

inline fn policy_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid_request_tuple"; }
    if rc == 2 { return "malformed_policy_statement"; }
    if rc == 3 { return "denied_by_forbid_policy"; }
    if rc == 4 { return "denied_by_default_no_permit"; }
    return "unknown_policy_error";
}

// Statement line: "permit|principal|action|resource" or "forbid|principal|action|resource"
fn decide(
    policy_doc: const u8[:],
    principal:  const u8[:],
    action:     const u8[:],
    resource:   const u8[:],
) -> PolicyDecision {
    if principal.len == 0 || action.len == 0 || resource.len == 0 {
        return PolicyDecision { ok: false, rc: 1, allowed: false, .. };
    }
    var permits: i64 = 0;
    var forbids: i64 = 0;
    var start:   i64 = 0;
    for i in 0..policy_doc.len + 1 {
        if i == policy_doc.len || policy_doc[i] == 10 {
            if i > start {
                let line = policy_doc[start..i];
                var b1: i64 = -1; var b2: i64 = -1; var b3: i64 = -1;
                for j in line.len {
                    if line[j] == 124 {
                        if b1 < 0 { b1 = j; }
                        else if b2 < 0 { b2 = j; }
                        else if b3 < 0 { b3 = j; }
                        else { return PolicyDecision { ok: false, rc: 2, allowed: false, .. }; }
                    }
                }
                if b1 <= 0 || b2 <= b1 + 1 || b3 <= b2 + 1 || b3 + 1 >= line.len {
                    return PolicyDecision { ok: false, rc: 2, allowed: false, .. };
                }
                let eff = line[..b1];
                let is_p = eff == "permit";
                let is_f = eff == "forbid";
                if !is_p && !is_f {
                    return PolicyDecision { ok: false, rc: 2, allowed: false, .. };
                }
                let sp = line[b1 + 1..b2];
                let sa = line[b2 + 1..b3];
                let sr = line[b3 + 1..];
                if identity_policy_core::pat_match(sp, principal) && identity_policy_core::pat_match(sa, action) && identity_policy_core::pat_match(sr, resource) {
                    if is_p { permits += 1; } else { forbids += 1; }
                }
            }
            start = i + 1;
        }
    }
    if forbids > 0 {
        return PolicyDecision { ok: false, rc: 3, allowed: false, matched_permits: permits, matched_forbids: forbids };
    }
    if permits == 0 {
        return PolicyDecision { ok: false, rc: 4, allowed: false, matched_permits: 0, matched_forbids: 0 };
    }
    return PolicyDecision { ok: true, rc: 0, allowed: true, matched_permits: permits, matched_forbids: 0 };
}

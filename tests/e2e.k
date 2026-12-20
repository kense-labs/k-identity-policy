import std;
import identity_policy from "..";

fn main() {
    let pol = "permit|alice|*|repo:a\nforbid|alice|delete|repo:a\npermit|*|read|repo:pub";
    // 01: permit matched and no forbid
    let r1 = identity_policy::decide(pol, "alice", "write", "repo:a");
    assert(r1.ok && r1.allowed && r1.matched_permits == 1 && r1.matched_forbids == 0);

    // 02: diagnostics for forbid override, default deny, malformed policy
    let e1 = identity_policy::decide(pol, "alice", "delete", "repo:a");
    assert(!e1.ok && !e1.allowed && e1.rc == 3 && identity_policy::policy_diagnostic(e1.rc) == "denied_by_forbid_policy");
    let e2 = identity_policy::decide(pol, "bob", "write", "repo:pub");
    assert(!e2.ok && e2.rc == 4 && identity_policy::policy_diagnostic(e2.rc) == "denied_by_default_no_permit");
    let e3 = identity_policy::decide("badstmt", "alice", "read", "repo:a");
    assert(!e3.ok && e3.rc == 2 && identity_policy::policy_diagnostic(e3.rc) == "malformed_policy_statement");

    // 03: wildcard principal read
    let r2 = identity_policy::decide(pol, "guest", "read", "repo:pub");
    assert(r2.ok && r2.allowed);
    // diagnostic coverage
    assert(identity_policy::policy_diagnostic(0) == "ok");
    assert(identity_policy::policy_diagnostic(1) == "invalid_request_tuple");
    assert(identity_policy::policy_diagnostic(2) == "malformed_policy_statement");
    assert(identity_policy::policy_diagnostic(3) == "denied_by_forbid_policy");
    assert(identity_policy::policy_diagnostic(4) == "denied_by_default_no_permit");
    assert(identity_policy::policy_diagnostic(99) == "unknown_policy_error");
    assert(identity_policy::policy_diagnostic(-1) == "unknown_policy_error");
    // edge coverage
    let e_req = identity_policy::decide(pol, "", "read", "repo:a");
    assert(!e_req.ok && e_req.rc == 1);
    let e_eff = identity_policy::decide("allow|alice|read|repo:a", "alice", "read", "repo:a");
    assert(!e_eff.ok && e_eff.rc == 2);
    print("E2E OK");
}

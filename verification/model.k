import std;
import identity_policy from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    let pol = "permit|alice|*|doc:1\nforbid|alice|del|doc:1\npermit|*|read|doc:2";
    let users = ["alice", "bob"];
    let acts = ["read", "write", "del"];
    let ress = ["doc:1", "doc:2", "doc:3"];
    for ui in 2 {
        for ai in 3 {
            for ri in 3 {
                let r = identity_policy::decide(pol, users[ui], acts[ai], ress[ri]);
                let exp = (ui == 0 && ri == 0 && ai != 2) || (ri == 1 && ai == 0);
                let post = if exp {
                    r.rc == 0 && r.allowed && r.matched_permits >= 1 && r.matched_forbids == 0
                } else {
                    r.rc != 0 && !r.allowed
                };
                law(idx, exp, r.ok, post);
                idx += 1;
            }
        }
    }
}

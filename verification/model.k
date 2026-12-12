import std;
import agent_client from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
var invocations = 0;
fn next(prompt: const u8[:], i: i64, reply: const u8[:], payload: u8[>..]&) -> i64 {
    if i == 0 { invocations += 1; payload.append("AB"); return 1; }
    if i == 1 { payload.append(prompt); return 2; }
    return 3;
}
fn tool(name: const u8[:], out: u8[>..]&) -> bool { out.append("x"); return name == "a"; }
fn main() {
    var k = 0;
    for limit in 3 { for size in 7 { for count in 3 { for fault in 2 {
        var c = agent_client::Client { requests: limit, bytes: size, tools: count, .. };
        let before = invocations; var out = str("!");
        let rc = agent_client::complete(c, if fault == 0 { "a" } else { "b" }, out, next, tool);
        let start = limit > 0 && size > 0;
        let want = start && size >= 4 && count >= 1 && fault == 0;
        let launched = if start { 1 } else { 0 };
        let used = if start && size >= 3 && count > 0 { 1 } else { 0 };
        let spent = if !start || size < 2 { 0 } else { if size == 2 { 2 } else { if want { 4 } else { 3 } } };
        law(k, want, rc == 0, invocations - before == launched && c.used == launched && c.requests == limit - launched && c.tools == count - used && c.bytes == size - spent && !c.active && out[..] == (if want { "!AB" } else { "!" })); k += 1;
    } } } }
}

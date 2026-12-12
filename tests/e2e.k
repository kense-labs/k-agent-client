import std;
import agent_client from "..";
var calls = 0;
fn mock(prompt: const u8[:], seq: i64, reply: const u8[:], payload: u8[>..]&) -> i64 {
    if seq == 0 { calls += 1; payload.append("hello "); return 1; }
    if seq == 1 { payload.append(prompt); return 2; }
    if seq == 2 { payload.append(reply); return 1; }
    return 3;
}
fn tool(name: const u8[:], out: u8[>..]&) -> bool {
    if name != "name" { return false; } out.append("K"); return true;
}
fn main() {
    var c = agent_client::Client { requests: 2, bytes: 64, tools: 2, .. }; var other = agent_client::Client { requests: 1, bytes: 4, .. };
    var out = str(""); assert(agent_client::complete(c, "name", out, mock, tool) == 0 && out[..] == "hello K");
    assert(c.log[0].chunks == 2 && c.log[0].tools == 1 && c.log[0].bytes == 12);
    assert(agent_client::client_diagnostic(agent_client::complete(c, "missing", out, mock, tool)) == "tool failed" && out[..] == "hello K");
    assert(agent_client::complete(c, "name", out, mock, tool) == 2 && calls == 2 && c.used == 2 && c.log[1].status == 4);
    assert(agent_client::complete(other, "name", out, mock, tool) == 2 && other.log[0].tools == 0 && calls == 3 && out[..] == "hello K");
    print("E2E OK");
}

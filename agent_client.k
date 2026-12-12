namespace agent_client;
import std;
struct Entry { status: i64 = 0, chunks: i64 = 0, tools: i64 = 0, bytes: i64 = 0, }
root struct Client { requests: i64 = 0, bytes: i64 = 0, tools: i64 = 0, used: i64 = 0, log: Entry[128] = [Entry { .. }; 128], active: bool = false, }
fn client_diagnostic(rc: i64) -> const u8[:] {
    let labels = ["ok", "invalid input", "budget exhausted", "provider failed", "tool failed", "stream incomplete"];
    if rc < 0 || rc >= labels.len { return "unknown"; } return labels[rc];
}
fn finish(c: Client&, status: i64) -> i64 {
    c.log[c.used - 1].status = status; c.active = false; return status;
}
// Next returns 1 for a text fragment, 2 for a tool request and 3 for end.
// Each tool result is passed back on the next call. No commands are executed here.
fn complete<Next, Tool>(c: Client&, prompt: const u8[:], out: u8[>..]&) -> i64 {
    if c.active || prompt.len == 0 || prompt.len > 65536 || c.used < 0 || c.tools < 0 { return 1; }
    if c.requests <= 0 || c.bytes <= 0 || c.used >= 128 { return 2; }
    c.active = true; c.requests -= 1; let at = c.used; c.used += 1; c.log[at] = Entry { .. };
    var staged = str(""); var reply = str("");
    for seq in 256 {
        var payload = str(""); let kind = Next(prompt, seq, reply[..], payload);
        reply.resize(0);
        if kind == 3 { out.append(staged); return finish(c, 0); }
        if kind != 1 && kind != 2 { return finish(c, 3); }
        if payload.len > c.bytes || payload.len > 1048576 - staged.len { return finish(c, 2); }
        c.bytes -= payload.len; c.log[at].bytes += payload.len;
        if kind == 1 { staged.append(payload); c.log[at].chunks += 1; }
        else {
            if c.tools == 0 { return finish(c, 2); } c.tools -= 1; c.log[at].tools += 1;
            if !Tool(payload[..], reply) { return finish(c, 4); }
            if reply.len > c.bytes { return finish(c, 2); } c.bytes -= reply.len; c.log[at].bytes += reply.len;
        }
    }
    return finish(c, 5);
}

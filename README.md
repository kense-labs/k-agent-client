# k-agent-client

K1761 · 统一模型请求接口 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

同步拉取式流接口，由调用者传入提供方和工具回调。每请求最多 256 次拉取，文本暂存至结束才提交，工具失败也记账。最多 128 个请求记录。预算按请求次数、响应与工具数据字节、工具次数统计，不等于模型计费令牌。未验证回调自身的资源开销或外部副作用。

## 使用与验证

在消费项目运行 `k add kense-labs/k-agent-client` 和 `k lock`，然后在源码中使用 `import agent_client;`。

[实现](agent_client.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

请求额度 0–2、数据字节 0–6、工具次数 0–2 与成功或失败工具。独立检验提供方实际调用次数、三类预算变化、输出及活动状态。端到端另验连续请求、上下文隔离与工具结果回传。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。

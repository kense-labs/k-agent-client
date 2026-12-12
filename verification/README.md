# 有限域契约验证

- 实现提交 `9df7fbcfbd2e5f38738bcb6a9474925643b6af8e`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为同步拉取式流接口，由调用者传入提供方和工具回调。每请求最多 256 次拉取，文本暂存至结束才提交，工具失败也记账。最多 128 个请求记录。预算按请求次数、响应与工具数据字节、工具次数统计，不等于模型计费令牌。未验证回调自身的资源开销或外部副作用。
- [独立判据及枚举](model.k) 生成 126 个观察值，期望为真的有 12 个，为假的有 114 个。
- 输入边界为请求额度 0–2、数据字节 0–6、工具次数 0–2 与成功或失败工具。独立检验提供方实际调用次数、三类预算变化、输出及活动状态。端到端另验连续请求、上下文隔离与工具结果回传。
- 契约文件 SHA-256 为 `b7e5a752a15a78876eb4e7336296a7ae1d72612658feb45b21e75c013ad737ae`。

## 结果

```text
states: 251 generated, 126 distinct, 0 left on queue, depth 2
actions (times enabled): Done=125 Evaluate=125
VERDICT: PASS
states: 253 generated, 127 distinct, 0 left on queue, depth 2
actions (times enabled): Done=126 Evaluate=126
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `c.requests <= 0` 改为 `c.requests < 0` 后，第 6 号观察值出现反例。预期 0，实际 0，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。

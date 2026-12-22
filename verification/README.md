# 有限域契约验证

- 实现提交 `dc711dcc1170d9fa2f77802cd536418eab567ba9`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为XML Property List (<dict><key>..</key><string/integer/true/false/></dict>) 解析，检测重复键、未闭合标签与非法值标签。
- [独立判据及枚举](model.k) 生成 25 个观察值，期望为真的有 4 个，为假的有 21 个。
- 输入边界为覆盖合法键值对、重复键、缺失闭合标签与非法值标签共 24 组样本。
- 契约文件 SHA-256 为 `c4b3d1db56070a0f098e209f4f2fbed4ca108eaf9a705ce4d883363970a3f394`。

## 结果

```text
states: 49 generated, 25 distinct, 0 left on queue, depth 2
actions (times enabled): Done=24 Evaluate=24
VERDICT: PASS
states: 51 generated, 26 distinct, 0 left on queue, depth 2
actions (times enabled): Done=25 Evaluate=25
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `if dup_idx >= 0 {` 改为 `if dup_idx > 999 {` 后，第 7 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。

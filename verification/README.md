# 有限域契约验证

- 实现提交 `e9c3563c024cfd7c248befcab883c8506d468797`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为在完整 KB01 日志中读指定键的历史值、存活状态、创建和修改修订、最近一次删除后的写入计数及已观察的全局修订。允许指定最早可读修订。按新到旧列出半开区间内的键历史。要求保留完整历史，读取下限不物理删除数据。未实现远程读、并发、压缩后的计数重建或跨日志合并。
- [独立判据及枚举](model.k) 生成 1584 个观察值，期望为真的有 768 个，为假的有 816 个。
- 输入边界为四次双键批次的十六种删除序列、十一个查询点、三种下限和三类键。用逆向连续写入数核对正向版本重建，检查删除、空值、不存在和失败隔离。另测版本区间、截断重开、原子写入及范围迭代。未覆盖任意长历史或实际磁盘故障。
- 契约文件 SHA-256 为 `37964d46b0b9847e2ceaa3933b60d74990796cc32ffe1592c7fa4af4aaa8d7e5`。

## 结果

```text
states: 3167 generated, 1584 distinct, 0 left on queue, depth 2
actions (times enabled): Done=1583 Evaluate=1583
VERDICT: PASS
states: 3169 generated, 1585 distinct, 0 left on queue, depth 2
actions (times enabled): Done=1584 Evaluate=1584
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `r.revision > at` 改为 `r.revision >= at` 后，第 27 号观察值出现反例。预期 1，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。

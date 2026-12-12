# k-kv-version

K0640 · 多版本读视图 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

在完整 KB01 日志中读指定键的历史值、存活状态、创建和修改修订、最近一次删除后的写入计数及已观察的全局修订。允许指定最早可读修订。按新到旧列出半开区间内的键历史。要求保留完整历史，读取下限不物理删除数据。未实现远程读、并发、压缩后的计数重建或跨日志合并。

## 使用与验证

在消费项目运行 `k add kense-labs/k-kv-version` 和 `k lock`，然后在源码中使用 `import kv_version;`。

[实现](kv_version.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

四次双键批次的十六种删除序列、十一个查询点、三种下限和三类键。用逆向连续写入数核对正向版本重建，检查删除、空值、不存在和失败隔离。另测版本区间、截断重开、原子写入及范围迭代。未覆盖任意长历史或实际磁盘故障。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。

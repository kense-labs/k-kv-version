# k-kv-version

K0640 · 多版本读视图 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

在完整 KB01 日志中读指定键的历史值、存活状态、创建和修改修订、最近一次删除后的写入计数及已观察的全局修订。允许指定最早可读修订。按新到旧列出半开区间内的键历史。要求保留完整历史，读取下限不物理删除数据。未实现远程读、并发、压缩后的计数重建或跨日志合并。

## 架构与安装

根门面 [`kv_version.k`](kv_version.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import kv_version;`：

```sh
k add kense-labs/k-kv-version --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](kv_version.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：四次双键批次的十六种删除序列、十一个查询点、三种下限和三类键。用逆向连续写入数核对正向版本重建，检查删除、空值、不存在和失败隔离。另测版本区间、截断重开、原子写入及范围迭代。未覆盖任意长历史或实际磁盘故障。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。

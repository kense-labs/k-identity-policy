# k-identity-policy

K0497 · 声明式授权引擎 · **v0.1.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

声明式授权策略引擎（Cedar/IAM 语义）：支持 forbid 覆盖 permit、通配符匹配与默认拒绝。

## 架构与安装

根门面 [`identity_policy.k`](identity_policy.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import identity_policy;`：

```sh
k add kense-labs/k-identity-policy --version "^0.1.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](identity_policy.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：permit/forbid 规则组合、通配匹配、冲突覆盖及非法策略语句校验。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。

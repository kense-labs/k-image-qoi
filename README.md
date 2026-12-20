# k-image-qoi

K1411 · 轻量无损编码 · **v0.1.1** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

纯 K QOI (Quite OK Image) 轻量无损编解码器，真实解码 qoif 14 字节头、QOI_OP_RGB/RGBA/RUN 操作码与 8 字节结束标记，核对解码像素总数。

## 架构与安装

根门面 [`image_qoi.k`](image_qoi.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import image_qoi;`：

```sh
k add kense-labs/k-image-qoi --version "^0.1.1"
k lock
k audit
```

## 本地验证与版本演进

[实现](image_qoi.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：宽高、通道(3/4/5)、运行长度解码与尾标完整度共 32 组 QOI 码流验证。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。

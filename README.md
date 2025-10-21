# VolcSDK

🌋 火山引擎 Elixir SDK - Volcengine SDK for Elixir

[![Hex.pm](https://img.shields.io/hexpm/v/volc_sdk_ex.svg)](https://hex.pm/packages/volc_sdk_ex)
[![Documentation](https://img.shields.io/badge/documentation-hexdocs-blue.svg)](https://hexdocs.pm/volc_sdk_ex)
[![License](https://img.shields.io/hexpm/l/volc_sdk_ex.svg)](https://github.com/zven21/volc_sdk_ex/blob/main/LICENSE)

## 特性

- ✅ 完整的火山引擎 API 签名认证
- ✅ 支持主流火山引擎服务
- ✅ 简洁易用的 Elixir API
- ✅ 完善的类型定义和文档
- ✅ 基于 Tesla 的灵活 HTTP 客户端
- ✅ 完善的测试覆盖

## 安装

在 `mix.exs` 中添加依赖：

```elixir
def deps do
  [
    {:volc_sdk_ex, "~> 0.1.0"}
  ]
end
```

## 配置

在 `config/config.exs` 中配置您的火山引擎凭证：

```elixir
config :volc_sdk_ex,
  access_key_id: "your_access_key_id",
  secret_access_key: "your_secret_access_key",
  region: "cn-beijing"
```

也可以通过环境变量配置：

```bash
export VOLC_ACCESS_KEY_ID=your_access_key_id
export VOLC_SECRET_ACCESS_KEY=your_secret_access_key
export VOLC_REGION=cn-beijing
```

## 快速开始

### 基础使用

```elixir
# 配置客户端
client = VolcSDK.Client.new(
  access_key_id: "your_access_key_id",
  secret_access_key: "your_secret_access_key",
  region: "cn-beijing"
)

# 调用 API
{:ok, response} = VolcSDK.request(
  client,
  service: "iam",
  action: "ListUsers",
  version: "2018-01-01"
)
```

### IAM 服务示例

```elixir
# 列出用户
{:ok, users} = VolcSDK.Services.IAM.list_users(client)

# 创建用户
{:ok, user} = VolcSDK.Services.IAM.create_user(
  client,
  "username",
  "显示名称",
  email: "user@example.com"
)
```

### OCR 服务示例

```elixir
# 识别营业执照
{:ok, license} = VolcSDK.Services.OCR.scan_license(
  client,
  "https://example.com/license.jpg"
)

# 识别身份证
{:ok, id_card} = VolcSDK.Services.OCR.scan_id_card(
  client,
  "https://example.com/id_card.jpg",
  side: "front"
)

# 识别银行卡
{:ok, bank_card} = VolcSDK.Services.OCR.scan_bank_card(
  client,
  "https://example.com/bank_card.jpg"
)
```

### SMS 服务示例

```elixir
# 配置短信服务（在 config.exs 中）
config :volc_sdk_ex, VolcSDK.Services.SMS,
  sms_account: "your_sms_account",
  sign_name: "your_sign_name"

# 发送验证码
{:ok, :sent} = VolcSDK.Services.SMS.send_code(
  client,
  "13800138000",
  "1234",
  template_id: "ST_xxx"
)

# 发送模板短信
{:ok, :sent} = VolcSDK.Services.SMS.send_template_sms(
  client,
  phone_numbers: "13800138000",
  template_id: "ST_xxx",
  template_param: %{"name" => "张三", "code" => "1234"}
)

# 批量发送
{:ok, result} = VolcSDK.Services.SMS.send_batch_sms(
  client,
  [
    %{phone_number: "13800138000", template_param: %{"code" => "1234"}},
    %{phone_number: "13800138001", template_param: %{"code" => "5678"}}
  ],
  template_id: "ST_xxx"
)
```

## 支持的服务

### 已实现
- [x] **IAM** (身份与访问管理) - 用户、角色、权限管理
- [x] **OCR** (光学字符识别) - 营业执照、身份证、银行卡等识别
- [x] **SMS** (短信服务) - 验证码、通知短信发送

## 架构设计

```
volc_sdk_ex/
├── lib/
│   ├── volc_sdk.ex              # 主入口模块
│   ├── volc_sdk/
│   │   ├── client.ex            # 客户端配置
│   │   ├── config.ex            # 配置管理
│   │   ├── signer.ex            # 签名器（AWS Signature V4）
│   │   ├── request.ex           # 请求构建
│   │   ├── http.ex              # HTTP 客户端（基于 Tesla）
│   │   ├── error.ex             # 错误处理
│   │   └── services/            # 各服务实现
│   │       ├── iam.ex           # ✅ IAM 服务
│   │       ├── ocr.ex           # ✅ OCR 服务
│   │       ├── sms.ex           # ✅ SMS 服务
│   │       └── ...              # 更多服务开发中
├── examples/                    # 示例代码
│   ├── iam_example.exs
│   ├── ocr_example.exs
│   └── sms_example.exs
├── test/
└── mix.exs
```

## API 文档

详细的 API 文档请访问 [HexDocs](https://hexdocs.pm/volc_sdk_ex)。

## 开发

```bash
# 获取依赖
mix deps.get

# 运行测试
mix test

# 代码格式化
mix format

# 代码质量检查
mix credo

# 类型检查
mix dialyzer

# 生成文档
mix docs
```

## 贡献指南

欢迎贡献！请遵循以下步骤：

1. Fork 本仓库
2. 创建特性分支 (`git checkout -b feature/amazing-feature`)
3. 提交更改 (`git commit -m 'Add some amazing feature'`)
4. 推送到分支 (`git push origin feature/amazing-feature`)
5. 创建 Pull Request

## 许可证

本项目采用 MIT 许可证 - 详见 [LICENSE](LICENSE) 文件。

## 作者

- [@zven21](https://github.com/zven21)

## 链接

- [火山引擎官网](https://www.volcengine.com/)
- [火山引擎 API 文档](https://www.volcengine.com/docs/)
- [Hex.pm](https://hex.pm/packages/volc_sdk_ex)
- [GitHub](https://github.com/zven21/volc_sdk_ex)

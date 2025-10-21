#!/usr/bin/env elixir

# 火山引擎短信服务使用示例
#
# 使用方法:
#   1. 配置环境变量:
#      export VOLC_ACCESS_KEY_ID=your_key
#      export VOLC_SECRET_ACCESS_KEY=your_secret
#
#   2. 在 config/config.exs 中配置短信账号和签名:
#      config :volc_sdk_ex, VolcSDK.Services.SMS,
#        sms_account: "your_sms_account",
#        sign_name: "your_sign_name"
#
#   3. 运行示例:
#      mix run examples/sms_example.exs

Mix.install([
  {:volc_sdk_ex, path: "."}
])

# 配置客户端
client = VolcSDK.Client.new(
  access_key_id: System.get_env("VOLC_ACCESS_KEY_ID"),
  secret_access_key: System.get_env("VOLC_SECRET_ACCESS_KEY"),
  region: "cn-beijing"
)

IO.puts("🌋 火山引擎短信服务示例\n")

# 注意：以下示例需要真实的手机号和模板 ID，请根据实际情况修改

# 1. 发送验证码短信
IO.puts("1️⃣ 发送验证码短信:")

case VolcSDK.Services.SMS.send_code(
       client,
       "13800138000",
       "1234",
       template_id: "ST_xxx",
       sms_account: "your_account",
       sign_name: "your_sign"
     ) do
  {:ok, :sent} ->
    IO.puts("✅ 短信发送成功！")

  {:error, error} ->
    IO.puts("❌ 短信发送失败: #{Exception.message(error)}")
end

IO.puts("\n" <> String.duplicate("-", 50) <> "\n")

# 2. 发送模板短信
IO.puts("2️⃣ 发送模板短信:")

case VolcSDK.Services.SMS.send_template_sms(
       client,
       phone_numbers: "13800138000",
       template_id: "ST_xxx",
       template_param: %{
         "name" => "张三",
         "code" => "1234",
         "time" => "5分钟"
       },
       sms_account: "your_account",
       sign_name: "your_sign"
     ) do
  {:ok, :sent} ->
    IO.puts("✅ 短信发送成功！")

  {:error, error} ->
    IO.puts("❌ 短信发送失败: #{Exception.message(error)}")
end

IO.puts("\n" <> String.duplicate("-", 50) <> "\n")

# 3. 批量发送个性化短信
IO.puts("3️⃣ 批量发送个性化短信:")

messages = [
  %{
    phone_number: "13800138000",
    template_param: %{"name" => "张三", "code" => "1234"}
  },
  %{
    phone_number: "13800138001",
    template_param: %{"name" => "李四", "code" => "5678"}
  }
]

case VolcSDK.Services.SMS.send_batch_sms(
       client,
       messages,
       template_id: "ST_xxx",
       sms_account: "your_account",
       sign_name: "your_sign"
     ) do
  {:ok, result} ->
    IO.puts("✅ 批量短信发送成功！")
    IO.inspect(result, label: "发送结果")

  {:error, error} ->
    IO.puts("❌ 批量短信发送失败: #{Exception.message(error)}")
end

IO.puts("\n✅ 示例执行完成！")

IO.puts("""

💡 使用提示:

1. 请替换示例中的手机号为真实的测试手机号
2. 请使用您在火山引擎控制台创建的真实模板 ID
3. 请确保模板参数与模板内容匹配
4. 建议在配置文件中设置 sms_account 和 sign_name，避免每次调用时传递

配置示例（config/config.exs）:
config :volc_sdk_ex, VolcSDK.Services.SMS,
  sms_account: "80aeafd6",
  sign_name: "某某科技"

配置后可以简化调用:
VolcSDK.Services.SMS.send_code(
  client,
  "13800138000",
  "1234",
  template_id: "ST_xxx"
)
""")


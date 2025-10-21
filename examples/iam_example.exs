#!/usr/bin/env elixir

# 火山引擎 IAM 服务使用示例
#
# 使用方法:
#   1. 配置环境变量:
#      export VOLC_ACCESS_KEY_ID=your_key
#      export VOLC_SECRET_ACCESS_KEY=your_secret
#
#   2. 运行示例:
#      mix run examples/iam_example.exs

Mix.install([
  {:volc_sdk_ex, path: "."}
])

# 配置（也可以通过环境变量）
client = VolcSDK.Client.new(
  access_key_id: System.get_env("VOLC_ACCESS_KEY_ID"),
  secret_access_key: System.get_env("VOLC_SECRET_ACCESS_KEY"),
  region: "cn-beijing"
)

IO.puts("🌋 火山引擎 IAM 服务示例\n")

# 1. 列出用户
IO.puts("1️⃣ 列出所有用户:")
case VolcSDK.Services.IAM.list_users(client) do
  {:ok, response} ->
    IO.inspect(response, label: "用户列表")
    
  {:error, error} ->
    IO.puts("❌ 错误: #{Exception.message(error)}")
end

IO.puts("\n" <> String.duplicate("-", 50) <> "\n")

# 2. 创建用户
IO.puts("2️⃣ 创建测试用户:")
case VolcSDK.Services.IAM.create_user(client, "sdk_test_user", "SDK测试用户",
       description: "由 Elixir SDK 创建的测试用户",
       email: "test@example.com"
     ) do
  {:ok, response} ->
    IO.inspect(response, label: "创建成功")
    
  {:error, error} ->
    IO.puts("❌ 错误: #{Exception.message(error)}")
end

IO.puts("\n" <> String.duplicate("-", 50) <> "\n")

# 3. 获取用户信息
IO.puts("3️⃣ 获取用户信息:")
case VolcSDK.Services.IAM.get_user(client, "sdk_test_user") do
  {:ok, response} ->
    IO.inspect(response, label: "用户信息")
    
  {:error, error} ->
    IO.puts("❌ 错误: #{Exception.message(error)}")
end

IO.puts("\n" <> String.duplicate("-", 50) <> "\n")

# 4. 更新用户
IO.puts("4️⃣ 更新用户信息:")
case VolcSDK.Services.IAM.update_user(client, "sdk_test_user",
       display_name: "SDK测试用户（已更新）",
       description: "更新后的描述"
     ) do
  {:ok, response} ->
    IO.inspect(response, label: "更新成功")
    
  {:error, error} ->
    IO.puts("❌ 错误: #{Exception.message(error)}")
end

IO.puts("\n" <> String.duplicate("-", 50) <> "\n")

# 5. 删除用户
IO.puts("5️⃣ 删除测试用户:")
case VolcSDK.Services.IAM.delete_user(client, "sdk_test_user") do
  {:ok, response} ->
    IO.inspect(response, label: "删除成功")
    
  {:error, error} ->
    IO.puts("❌ 错误: #{Exception.message(error)}")
end

IO.puts("\n✅ 示例执行完成！")


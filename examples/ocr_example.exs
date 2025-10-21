#!/usr/bin/env elixir

# 火山引擎 OCR 服务使用示例
#
# 使用方法:
#   1. 配置环境变量:
#      export VOLC_ACCESS_KEY_ID=your_key
#      export VOLC_SECRET_ACCESS_KEY=your_secret
#
#   2. 运行示例:
#      mix run examples/ocr_example.exs

Mix.install([
  {:volc_sdk_ex, path: "."}
])

# 配置客户端
client = VolcSDK.Client.new(
  access_key_id: System.get_env("VOLC_ACCESS_KEY_ID"),
  secret_access_key: System.get_env("VOLC_SECRET_ACCESS_KEY"),
  region: "cn-beijing"
)

IO.puts("🌋 火山引擎 OCR 服务示例\n")

# 1. 营业执照识别
IO.puts("1️⃣ 营业执照识别:")
license_url = "https://example.com/license.jpg"

case VolcSDK.Services.OCR.scan_license(client, license_url) do
  {:ok, license} ->
    IO.puts("✅ 识别成功！")
    IO.puts("企业名称: #{license.license_name}")
    IO.puts("统一社会信用代码: #{license.credit_code}")
    IO.puts("法定代表人: #{license.legal_person}")
    IO.puts("注册地址: #{license.license_address}")
    IO.puts("注册资本: #{license.registered_capital}")
    IO.puts("成立日期: #{license.registration_date}")
    IO.puts("企业类型: #{license.license_type}")

  {:error, error} ->
    IO.puts("❌ 识别失败: #{Exception.message(error)}")
end

IO.puts("\n" <> String.duplicate("-", 50) <> "\n")

# 2. 身份证识别
IO.puts("2️⃣ 身份证识别（正面）:")
id_card_url = "https://example.com/id_card_front.jpg"

case VolcSDK.Services.OCR.scan_id_card(client, id_card_url, side: "front") do
  {:ok, id_card} ->
    IO.puts("✅ 识别成功！")
    IO.inspect(id_card, label: "身份证信息")

  {:error, error} ->
    IO.puts("❌ 识别失败: #{Exception.message(error)}")
end

IO.puts("\n" <> String.duplicate("-", 50) <> "\n")

# 3. 银行卡识别
IO.puts("3️⃣ 银行卡识别:")
bank_card_url = "https://example.com/bank_card.jpg"

case VolcSDK.Services.OCR.scan_bank_card(client, bank_card_url) do
  {:ok, bank_card} ->
    IO.puts("✅ 识别成功！")
    IO.inspect(bank_card, label: "银行卡信息")

  {:error, error} ->
    IO.puts("❌ 识别失败: #{Exception.message(error)}")
end

IO.puts("\n" <> String.duplicate("-", 50) <> "\n")

# 4. 通用 OCR 识别
IO.puts("4️⃣ 通用 OCR 识别:")
image_url = "https://example.com/text_image.jpg"

case VolcSDK.Services.OCR.general_ocr(client, image_url: image_url) do
  {:ok, result} ->
    IO.puts("✅ 识别成功！")
    IO.inspect(result, label: "识别结果")

  {:error, error} ->
    IO.puts("❌ 识别失败: #{Exception.message(error)}")
end

IO.puts("\n✅ 示例执行完成！")
IO.puts("\n💡 提示: 请替换示例中的图片 URL 为真实的图片地址进行测试。")


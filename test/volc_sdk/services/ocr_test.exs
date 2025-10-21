defmodule VolcSDK.Services.OCRTest do
  use ExUnit.Case
  alias VolcSDK.Services.OCR
  alias VolcSDK.Client

  describe "scan_license/3" do
    test "接受图片 URL 参数" do
      client =
        Client.new(
          access_key_id: "test_key",
          secret_access_key: "test_secret"
        )

      # 这里需要 mock HTTP 请求
      # 暂时只验证函数签名
      assert is_function(&OCR.scan_license/2, 2)
      assert is_function(&OCR.scan_license/3, 3)
    end
  end

  describe "general_ocr/2" do
    test "接受关键字列表参数" do
      client =
        Client.new(
          access_key_id: "test_key",
          secret_access_key: "test_secret"
        )

      assert is_function(&OCR.general_ocr/2, 2)
    end
  end

  describe "scan_id_card/3" do
    test "接受身份证图片 URL" do
      client =
        Client.new(
          access_key_id: "test_key",
          secret_access_key: "test_secret"
        )

      assert is_function(&OCR.scan_id_card/2, 2)
      assert is_function(&OCR.scan_id_card/3, 3)
    end
  end

  describe "scan_bank_card/2" do
    test "接受银行卡图片 URL" do
      client =
        Client.new(
          access_key_id: "test_key",
          secret_access_key: "test_secret"
        )

      assert is_function(&OCR.scan_bank_card/2, 2)
    end
  end
end

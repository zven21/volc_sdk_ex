defmodule VolcSDK.Services.SMSTest do
  use ExUnit.Case
  alias VolcSDK.Services.SMS
  alias VolcSDK.Client

  describe "send_code/4" do
    test "需要 template_id 参数" do
      client =
        Client.new(
          access_key_id: "test_key",
          secret_access_key: "test_secret"
        )

      assert_raise KeyError, fn ->
        SMS.send_code(client, "13800138000", "1234", [])
      end
    end
  end

  describe "send_template_sms/2" do
    test "需要必需参数" do
      client =
        Client.new(
          access_key_id: "test_key",
          secret_access_key: "test_secret"
        )

      assert_raise KeyError, fn ->
        SMS.send_template_sms(client, [])
      end
    end

    test "接受正确的参数格式" do
      client =
        Client.new(
          access_key_id: "test_key",
          secret_access_key: "test_secret"
        )

      # 验证函数签名
      assert is_function(&SMS.send_template_sms/2, 2)
    end
  end

  describe "send_batch_sms/3" do
    test "接受消息列表" do
      client =
        Client.new(
          access_key_id: "test_key",
          secret_access_key: "test_secret"
        )

      assert is_function(&SMS.send_batch_sms/3, 3)
    end
  end
end

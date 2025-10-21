defmodule VolcSDK.ClientTest do
  use ExUnit.Case
  alias VolcSDK.Client

  describe "new/1" do
    test "使用参数创建客户端" do
      client =
        Client.new(
          access_key_id: "test_key",
          secret_access_key: "test_secret"
        )

      assert client.access_key_id == "test_key"
      assert client.secret_access_key == "test_secret"
      assert client.region == "cn-beijing"
    end

    test "自定义区域" do
      client =
        Client.new(
          access_key_id: "test_key",
          secret_access_key: "test_secret",
          region: "ap-southeast-1"
        )

      assert client.region == "ap-southeast-1"
    end

    test "自定义超时" do
      client =
        Client.new(
          access_key_id: "test_key",
          secret_access_key: "test_secret",
          timeout: 60_000
        )

      assert client.timeout == 60_000
    end
  end

  describe "valid?/1" do
    test "有效的客户端配置" do
      client =
        Client.new(
          access_key_id: "test_key",
          secret_access_key: "test_secret"
        )

      assert Client.valid?(client)
    end

    test "无效的客户端配置 - 空的 access_key_id" do
      client = %Client{
        access_key_id: "",
        secret_access_key: "test_secret"
      }

      refute Client.valid?(client)
    end

    test "无效的客户端配置 - 空的 secret_access_key" do
      client = %Client{
        access_key_id: "test_key",
        secret_access_key: ""
      }

      refute Client.valid?(client)
    end
  end
end

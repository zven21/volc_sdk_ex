defmodule VolcSDK.SignerTest do
  use ExUnit.Case
  alias VolcSDK.Signer

  describe "sign/8" do
    test "生成正确的签名头" do
      method = :post
      url = "https://iam.volcengineapi.com"
      headers = [{"content-type", "application/json"}]
      body = ~s({"Action":"ListUsers","Version":"2018-01-01"})
      access_key_id = "test_key"
      secret_access_key = "test_secret"
      region = "cn-beijing"
      service = "iam"

      signed_headers =
        Signer.sign(
          method,
          url,
          headers,
          body,
          access_key_id,
          secret_access_key,
          region,
          service
        )

      # 验证包含必需的头
      assert Enum.any?(signed_headers, fn {k, _v} -> k == "authorization" end)
      assert Enum.any?(signed_headers, fn {k, _v} -> k == "x-date" end)
      assert Enum.any?(signed_headers, fn {k, _v} -> k == "x-content-sha256" end)

      # 验证 Authorization 头格式
      {_, auth_value} = Enum.find(signed_headers, fn {k, _v} -> k == "authorization" end)
      assert String.starts_with?(auth_value, "HMAC-SHA256 Credential=")
      assert String.contains?(auth_value, "SignedHeaders=")
      assert String.contains?(auth_value, "Signature=")
    end
  end
end

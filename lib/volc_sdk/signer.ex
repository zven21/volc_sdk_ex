defmodule VolcSDK.Signer do
  @moduledoc """
  火山引擎 API 签名器。

  实现火山引擎的签名认证机制（AWS Signature V4 兼容）。

  ## 签名流程

  1. 创建规范请求（Canonical Request）
  2. 创建待签名字符串（String to Sign）
  3. 计算签名（Signature）
  4. 构建 Authorization 头

  ## 参考文档

  - [火山引擎签名方法](https://www.volcengine.com/docs/6291/65568)
  """

  @type headers :: [{String.t(), String.t()}]
  @type query_params :: [{String.t(), String.t()}]

  @doc """
  签名请求。

  ## 参数

  - `method` - HTTP 方法（:get, :post, :put, :delete 等）
  - `url` - 请求 URL
  - `headers` - 请求头列表
  - `body` - 请求体（可选）
  - `access_key_id` - 访问密钥 ID
  - `secret_access_key` - 访问密钥
  - `region` - 区域
  - `service` - 服务名称

  ## 返回

  返回包含签名的完整请求头列表。

  ## 示例

      headers = VolcSDK.Signer.sign(
        :post,
        "https://iam.volcengineapi.com",
        [{"content-type", "application/json"}],
        ~s({"Action":"ListUsers"}),
        "your_access_key_id",
        "your_secret_access_key",
        "cn-beijing",
        "iam"
      )
  """
  @spec sign(
          atom(),
          String.t(),
          headers(),
          String.t(),
          String.t(),
          String.t(),
          String.t(),
          String.t()
        ) :: headers()
  def sign(method, url, headers, body, access_key_id, secret_access_key, region, service) do
    datetime = DateTime.utc_now()
    date = datetime |> DateTime.to_date() |> Date.to_string() |> String.replace("-", "")
    timestamp = format_timestamp(datetime)

    uri = URI.parse(url)
    headers = normalize_headers(headers)

    # 添加必需的头
    headers =
      headers
      |> put_header("host", uri.host || "")
      |> put_header("x-date", timestamp)
      |> put_header("x-content-sha256", hash_sha256(body))

    # 创建规范请求
    canonical_request =
      build_canonical_request(
        method,
        uri.path || "/",
        uri.query || "",
        headers,
        body
      )

    # 创建待签名字符串
    credential_scope = "#{date}/#{region}/#{service}/request"

    string_to_sign =
      build_string_to_sign(
        timestamp,
        credential_scope,
        canonical_request
      )

    # 计算签名
    signature =
      calculate_signature(
        secret_access_key,
        date,
        region,
        service,
        string_to_sign
      )

    # 构建 Authorization 头
    signed_headers = get_signed_headers(headers)

    authorization =
      "HMAC-SHA256 " <>
        "Credential=#{access_key_id}/#{credential_scope}, " <>
        "SignedHeaders=#{signed_headers}, " <>
        "Signature=#{signature}"

    put_header(headers, "authorization", authorization)
  end

  # 私有函数

  defp normalize_headers(headers) do
    headers
    |> Enum.map(fn {k, v} -> {String.downcase(k), String.trim(v)} end)
    |> Enum.sort()
  end

  defp put_header(headers, key, value) do
    key = String.downcase(key)
    headers = Enum.reject(headers, fn {k, _v} -> k == key end)
    [{key, value} | headers] |> Enum.sort()
  end

  defp build_canonical_request(method, path, query, headers, body) do
    canonical_method = method |> to_string() |> String.upcase()
    canonical_uri = URI.encode(path)
    canonical_query = canonicalize_query(query)
    canonical_headers = canonicalize_headers(headers)
    signed_headers = get_signed_headers(headers)
    payload_hash = hash_sha256(body)

    [
      canonical_method,
      canonical_uri,
      canonical_query,
      canonical_headers,
      "",
      signed_headers,
      payload_hash
    ]
    |> Enum.join("\n")
  end

  defp canonicalize_query(""), do: ""

  defp canonicalize_query(query) when is_binary(query) do
    query
    |> URI.decode_query()
    |> Enum.sort()
    |> Enum.map_join("&", fn {k, v} ->
      "#{URI.encode(k, &URI.char_unreserved?/1)}=#{URI.encode(v, &URI.char_unreserved?/1)}"
    end)
  end

  defp canonicalize_headers(headers) do
    headers
    |> Enum.map(fn {k, v} -> "#{k}:#{v}\n" end)
    |> Enum.join()
  end

  defp get_signed_headers(headers) do
    headers
    |> Enum.map(fn {k, _v} -> k end)
    |> Enum.join(";")
  end

  defp build_string_to_sign(timestamp, credential_scope, canonical_request) do
    [
      "HMAC-SHA256",
      timestamp,
      credential_scope,
      hash_sha256(canonical_request)
    ]
    |> Enum.join("\n")
  end

  defp calculate_signature(secret_key, date, region, service, string_to_sign) do
    k_date = hmac_sha256("HMAC" <> secret_key, date)
    k_region = hmac_sha256(k_date, region)
    k_service = hmac_sha256(k_region, service)
    k_signing = hmac_sha256(k_service, "request")

    hmac_sha256(k_signing, string_to_sign)
    |> Base.encode16(case: :lower)
  end

  defp hash_sha256(data) do
    :crypto.hash(:sha256, data)
    |> Base.encode16(case: :lower)
  end

  defp hmac_sha256(key, data) do
    :crypto.mac(:hmac, :sha256, key, data)
  end

  defp format_timestamp(datetime) do
    datetime
    |> DateTime.truncate(:second)
    |> DateTime.to_iso8601(:basic)
    |> String.replace(~r/[:\-]|\.\d+/, "")
  end
end

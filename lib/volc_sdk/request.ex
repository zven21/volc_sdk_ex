defmodule VolcSDK.Request do
  @moduledoc """
  请求构建器。

  负责构建发送到火山引擎 API 的请求。
  """

  alias VolcSDK.{Client, Signer, Error}

  @type t :: %__MODULE__{
          method: atom(),
          url: String.t(),
          headers: [{String.t(), String.t()}],
          body: String.t(),
          client: Client.t()
        }

  defstruct [:method, :url, :headers, :body, :client]

  @doc """
  构建请求。

  ## 参数

  - `client` - 客户端配置
  - `opts` - 请求选项
    - `:service` - 服务名称（必需）
    - `:action` - 操作名称（必需）
    - `:version` - API 版本（必需）
    - `:method` - HTTP 方法，默认 :post
    - `:params` - 查询参数或请求体参数
    - `:body` - 原始请求体（与 params 二选一）
    - `:headers` - 额外的请求头

  ## 示例

      {:ok, request} = VolcSDK.Request.build(
        client,
        service: "iam",
        action: "ListUsers",
        version: "2018-01-01"
      )
  """
  @spec build(Client.t(), keyword()) :: {:ok, t()} | {:error, term()}
  def build(%Client{} = client, opts) do
    with {:ok, service} <- fetch_required(opts, :service),
         {:ok, action} <- fetch_required(opts, :action),
         {:ok, version} <- fetch_required(opts, :version) do
      method = Keyword.get(opts, :method, :post)
      params = Keyword.get(opts, :params, %{})
      body = Keyword.get(opts, :body)
      extra_headers = Keyword.get(opts, :headers, [])

      url = build_url(client, service)
      {headers, body} = build_headers_and_body(method, action, version, params, body)
      headers = Enum.concat(headers, extra_headers)

      # 签名请求
      signed_headers =
        Signer.sign(
          method,
          url,
          headers,
          body,
          client.access_key_id,
          client.secret_access_key,
          client.region,
          service
        )

      request = %__MODULE__{
        method: method,
        url: url,
        headers: signed_headers,
        body: body,
        client: client
      }

      {:ok, request}
    end
  end

  # 私有函数

  defp fetch_required(opts, key) do
    case Keyword.fetch(opts, key) do
      {:ok, value} when is_binary(value) and byte_size(value) > 0 ->
        {:ok, value}

      {:ok, value} ->
        {:error, Error.validation_error("#{key} 不能为空", key: key, value: value)}

      :error ->
        {:error, Error.validation_error("缺少必需参数: #{key}", key: key)}
    end
  end

  defp build_url(client, service) do
    host = client.endpoint || build_default_endpoint(service, client.region)
    "https://#{host}"
  end

  defp build_default_endpoint(service, region) do
    "#{service}.#{region}.volcengineapi.com"
  end

  defp build_headers_and_body(method, action, version, params, nil)
       when method in [:get, :delete] do
    # GET/DELETE 请求使用查询参数
    query_params =
      params
      |> Map.put("Action", action)
      |> Map.put("Version", version)

    headers = [
      {"content-type", "application/x-www-form-urlencoded"}
    ]

    body = URI.encode_query(query_params)
    {headers, body}
  end

  defp build_headers_and_body(_method, action, version, params, nil) do
    # POST/PUT 等请求使用 JSON body
    body_params =
      params
      |> Map.put("Action", action)
      |> Map.put("Version", version)

    headers = [
      {"content-type", "application/json; charset=utf-8"}
    ]

    body = Jason.encode!(body_params)
    {headers, body}
  end

  defp build_headers_and_body(_method, _action, _version, _params, body) when is_binary(body) do
    # 使用原始 body
    headers = [
      {"content-type", "application/json; charset=utf-8"}
    ]

    {headers, body}
  end
end

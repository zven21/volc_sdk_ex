defmodule VolcSDK.HTTP do
  @moduledoc """
  HTTP 客户端模块。

  基于 Tesla 实现的 HTTP 客户端，负责执行实际的 HTTP 请求。
  """

  alias VolcSDK.{Request, Error}

  @doc """
  执行 HTTP 请求。

  ## 参数

  - `request` - 请求结构体

  ## 返回

  - `{:ok, response}` - 请求成功
  - `{:error, reason}` - 请求失败

  ## 示例

      {:ok, response} = VolcSDK.HTTP.execute(request)
  """
  @spec execute(Request.t()) :: {:ok, map()} | {:error, term()}
  def execute(%Request{} = request) do
    client = build_client(request.client)

    result =
      Tesla.request(client,
        method: request.method,
        url: request.url,
        headers: request.headers,
        body: request.body
      )

    handle_response(result)
  end

  # 私有函数

  defp build_client(client_config) do
    middleware = [
      {Tesla.Middleware.Timeout, timeout: client_config.timeout},
      Tesla.Middleware.Logger
    ]

    adapter = {client_config.adapter, []}

    Tesla.client(middleware, adapter)
  end

  defp handle_response({:ok, %Tesla.Env{status: status, body: body}}) when status in 200..299 do
    case decode_response(body) do
      {:ok, data} -> {:ok, data}
      {:error, reason} -> {:error, Error.decode_error(reason, body: body)}
    end
  end

  defp handle_response({:ok, %Tesla.Env{status: status, body: body}}) do
    case decode_response(body) do
      {:ok, data} ->
        {:error, Error.api_error(status, data)}

      {:error, _reason} ->
        {:error, Error.api_error(status, %{"message" => body})}
    end
  end

  defp handle_response({:error, reason}) do
    {:error, Error.network_error(reason)}
  end

  defp decode_response(body) when is_binary(body) do
    case Jason.decode(body) do
      {:ok, data} -> {:ok, data}
      {:error, reason} -> {:error, reason}
    end
  end

  defp decode_response(body), do: {:ok, body}
end

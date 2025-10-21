defmodule VolcSDK.Error do
  @moduledoc """
  错误处理模块。

  定义了 SDK 中使用的各种错误类型。
  """

  defexception [:type, :message, :details]

  @type t :: %__MODULE__{
          type: atom(),
          message: String.t(),
          details: map()
        }

  @doc """
  创建验证错误。

  用于参数验证失败的情况。
  """
  @spec validation_error(String.t(), keyword()) :: t()
  def validation_error(message, details \\ []) do
    %__MODULE__{
      type: :validation_error,
      message: message,
      details: Map.new(details)
    }
  end

  @doc """
  创建 API 错误。

  用于 API 返回错误响应的情况。
  """
  @spec api_error(integer(), map()) :: t()
  def api_error(status_code, response_body) do
    message =
      case response_body do
        %{"Error" => %{"Message" => msg}} -> msg
        %{"error" => %{"message" => msg}} -> msg
        %{"message" => msg} -> msg
        _ -> "API 请求失败"
      end

    %__MODULE__{
      type: :api_error,
      message: message,
      details: %{
        status_code: status_code,
        response: response_body
      }
    }
  end

  @doc """
  创建网络错误。

  用于网络请求失败的情况。
  """
  @spec network_error(term()) :: t()
  def network_error(reason) do
    message =
      case reason do
        :timeout -> "请求超时"
        :econnrefused -> "连接被拒绝"
        :nxdomain -> "域名解析失败"
        _ -> "网络请求失败: #{inspect(reason)}"
      end

    %__MODULE__{
      type: :network_error,
      message: message,
      details: %{reason: reason}
    }
  end

  @doc """
  创建解码错误。

  用于响应解码失败的情况。
  """
  @spec decode_error(term(), keyword()) :: t()
  def decode_error(reason, details \\ []) do
    %__MODULE__{
      type: :decode_error,
      message: "响应解码失败: #{inspect(reason)}",
      details: Map.new(details)
    }
  end

  @doc """
  创建签名错误。

  用于签名计算失败的情况。
  """
  @spec signing_error(String.t(), keyword()) :: t()
  def signing_error(message, details \\ []) do
    %__MODULE__{
      type: :signing_error,
      message: message,
      details: Map.new(details)
    }
  end

  @impl true
  def message(%__MODULE__{message: message, details: details}) do
    if map_size(details) > 0 do
      "#{message}\n详情: #{inspect(details)}"
    else
      message
    end
  end
end

defmodule VolcSDK.Client do
  @moduledoc """
  火山引擎 SDK 客户端配置模块。

  客户端保存了访问火山引擎 API 所需的认证信息和配置。

  ## 字段

  - `access_key_id` - 访问密钥 ID
  - `secret_access_key` - 访问密钥
  - `region` - 区域
  - `endpoint` - 自定义端点
  - `timeout` - 请求超时时间（毫秒）
  - `adapter` - HTTP 适配器
  """

  alias VolcSDK.Config

  @type t :: %__MODULE__{
          access_key_id: String.t(),
          secret_access_key: String.t(),
          region: String.t(),
          endpoint: String.t() | nil,
          timeout: pos_integer(),
          adapter: module()
        }

  @enforce_keys [:access_key_id, :secret_access_key]
  defstruct [
    :access_key_id,
    :secret_access_key,
    region: "cn-beijing",
    endpoint: nil,
    timeout: 30_000,
    adapter: Tesla.Adapter.Hackney
  ]

  @doc """
  创建新的客户端配置。

  ## 参数

  - `opts` - 配置选项关键字列表
    - `:access_key_id` - 访问密钥 ID（必需）
    - `:secret_access_key` - 访问密钥（必需）
    - `:region` - 区域，默认 "cn-beijing"
    - `:endpoint` - 自定义端点
    - `:timeout` - 超时时间，默认 30000 毫秒
    - `:adapter` - HTTP 适配器，默认 Tesla.Adapter.Hackney

  ## 示例

      # 从参数创建
      client = VolcSDK.Client.new(
        access_key_id: "your_key",
        secret_access_key: "your_secret",
        region: "cn-beijing"
      )

      # 从应用配置创建
      client = VolcSDK.Client.new()

      # 从环境变量创建
      client = VolcSDK.Client.new(
        access_key_id: System.get_env("VOLC_ACCESS_KEY_ID"),
        secret_access_key: System.get_env("VOLC_SECRET_ACCESS_KEY")
      )
  """
  @spec new(keyword()) :: t()
  def new(opts \\ []) do
    config = Config.load(opts)

    struct!(__MODULE__,
      access_key_id: Keyword.fetch!(config, :access_key_id),
      secret_access_key: Keyword.fetch!(config, :secret_access_key),
      region: Keyword.get(config, :region, "cn-beijing"),
      endpoint: Keyword.get(config, :endpoint),
      timeout: Keyword.get(config, :timeout, 30_000),
      adapter: Keyword.get(config, :adapter, Tesla.Adapter.Hackney)
    )
  end

  @doc """
  验证客户端配置是否有效。

  ## 示例

      iex> client = VolcSDK.Client.new(access_key_id: "key", secret_access_key: "secret")
      iex> VolcSDK.Client.valid?(client)
      true

      iex> client = %VolcSDK.Client{access_key_id: "", secret_access_key: "secret"}
      iex> VolcSDK.Client.valid?(client)
      false
  """
  @spec valid?(t()) :: boolean()
  def valid?(%__MODULE__{} = client) do
    String.length(client.access_key_id) > 0 &&
      String.length(client.secret_access_key) > 0
  end
end

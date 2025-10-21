defmodule VolcSDK.Config do
  @moduledoc """
  配置管理模块。

  负责从多个来源加载配置，优先级从高到低：
  1. 函数参数
  2. 环境变量
  3. 应用配置
  """

  @doc """
  加载配置。

  从多个来源合并配置，优先级：参数 > 环境变量 > 应用配置

  ## 示例

      # 从参数加载
      config = VolcSDK.Config.load(access_key_id: "key", secret_access_key: "secret")

      # 从环境变量加载
      # export VOLC_ACCESS_KEY_ID=key
      # export VOLC_SECRET_ACCESS_KEY=secret
      config = VolcSDK.Config.load()

      # 从应用配置加载
      # config :volc_sdk_ex, access_key_id: "key", secret_access_key: "secret"
      config = VolcSDK.Config.load()
  """
  @spec load(keyword()) :: keyword()
  def load(opts \\ []) do
    []
    |> Keyword.merge(from_app_config())
    |> Keyword.merge(from_env())
    |> Keyword.merge(opts)
    |> validate_required()
  end

  @doc """
  从应用配置加载。
  """
  @spec from_app_config() :: keyword()
  def from_app_config do
    Application.get_all_env(:volc_sdk_ex)
  end

  @doc """
  从环境变量加载。

  支持的环境变量：
  - `VOLC_ACCESS_KEY_ID` - 访问密钥 ID
  - `VOLC_SECRET_ACCESS_KEY` - 访问密钥
  - `VOLC_REGION` - 区域
  - `VOLC_ENDPOINT` - 自定义端点
  - `VOLC_TIMEOUT` - 超时时间（毫秒）
  """
  @spec from_env() :: keyword()
  def from_env do
    []
    |> put_env(:access_key_id, "VOLC_ACCESS_KEY_ID")
    |> put_env(:secret_access_key, "VOLC_SECRET_ACCESS_KEY")
    |> put_env(:region, "VOLC_REGION")
    |> put_env(:endpoint, "VOLC_ENDPOINT")
    |> put_env(:timeout, "VOLC_TIMEOUT", &String.to_integer/1)
  end

  # 私有函数

  defp put_env(config, key, env_var, transformer \\ & &1) do
    case System.get_env(env_var) do
      nil -> config
      "" -> config
      value -> Keyword.put(config, key, transformer.(value))
    end
  end

  defp validate_required(config) do
    required_keys = [:access_key_id, :secret_access_key]

    missing_keys =
      Enum.filter(required_keys, fn key ->
        value = Keyword.get(config, key)
        is_nil(value) || value == ""
      end)

    if missing_keys != [] do
      raise ArgumentError, """
      缺少必需的配置项: #{inspect(missing_keys)}

      请通过以下方式之一配置：

      1. 函数参数：
         VolcSDK.Client.new(
           access_key_id: "your_key",
           secret_access_key: "your_secret"
         )

      2. 环境变量：
         export VOLC_ACCESS_KEY_ID=your_key
         export VOLC_SECRET_ACCESS_KEY=your_secret

      3. 应用配置（config/config.exs）：
         config :volc_sdk_ex,
           access_key_id: "your_key",
           secret_access_key: "your_secret"
      """
    end

    config
  end
end

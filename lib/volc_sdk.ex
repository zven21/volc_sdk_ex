defmodule VolcSDK do
  @moduledoc """
  火山引擎 Elixir SDK 主入口模块。

  VolcSDK 提供了便捷的接口来调用火山引擎的各项服务 API。

  ## 快速开始

  ### 1. 配置凭证

  在 `config/config.exs` 中配置：

      config :volc_sdk_ex,
        access_key_id: "your_access_key_id",
        secret_access_key: "your_secret_access_key",
        region: "cn-beijing"

  ### 2. 创建客户端

      client = VolcSDK.Client.new(
        access_key_id: "your_access_key_id",
        secret_access_key: "your_secret_access_key"
      )

  ### 3. 调用 API

      {:ok, response} = VolcSDK.request(
        client,
        service: "iam",
        action: "ListUsers",
        version: "2018-01-01"
      )

  ## 支持的服务

  - IAM (身份与访问管理)
  - ECS (云服务器)
  - VPC (虚拟私有云)
  - RDS (云数据库)
  - 更多服务开发中...

  ## 配置选项

  - `:access_key_id` - 火山引擎访问密钥 ID
  - `:secret_access_key` - 火山引擎访问密钥
  - `:region` - 区域，默认 "cn-beijing"
  - `:endpoint` - 自定义端点 URL（可选）
  - `:timeout` - 请求超时时间（毫秒），默认 30000
  - `:adapter` - Tesla 适配器，默认 Tesla.Adapter.Hackney
  """

  alias VolcSDK.{Client, Request, HTTP}

  @type service :: String.t()
  @type action :: String.t()
  @type version :: String.t()
  @type params :: map()
  @type response :: {:ok, map()} | {:error, term()}

  @doc """
  使用客户端配置发起 API 请求。

  ## 参数

  - `client` - 客户端配置，通过 `VolcSDK.Client.new/1` 创建
  - `opts` - 请求选项
    - `:service` - 服务名称（必需）
    - `:action` - API 操作名称（必需）
    - `:version` - API 版本（必需）
    - `:params` - 请求参数（可选）
    - `:body` - 请求体（可选）
    - `:method` - HTTP 方法，默认 :post

  ## 示例

      client = VolcSDK.Client.new()

      # GET 请求
      {:ok, users} = VolcSDK.request(
        client,
        service: "iam",
        action: "ListUsers",
        version: "2018-01-01"
      )

      # POST 请求带参数
      {:ok, user} = VolcSDK.request(
        client,
        service: "iam",
        action: "CreateUser",
        version: "2018-01-01",
        params: %{
          "UserName" => "testuser",
          "DisplayName" => "测试用户"
        }
      )

  ## 返回值

  - `{:ok, response}` - 请求成功，返回响应数据
  - `{:error, reason}` - 请求失败，返回错误信息
  """
  @spec request(Client.t(), keyword()) :: response()
  def request(%Client{} = client, opts) do
    with {:ok, request} <- Request.build(client, opts),
         {:ok, response} <- HTTP.execute(request) do
      {:ok, response}
    end
  end

  @doc """
  使用默认客户端配置发起 API 请求。

  从应用配置中读取凭证信息创建客户端。

  ## 示例

      # 需要在 config.exs 中配置
      config :volc_sdk_ex,
        access_key_id: "your_key",
        secret_access_key: "your_secret"

      {:ok, response} = VolcSDK.request(
        service: "iam",
        action: "ListUsers",
        version: "2018-01-01"
      )
  """
  @spec request(keyword()) :: response()
  def request(opts) do
    client = Client.new()
    request(client, opts)
  end
end

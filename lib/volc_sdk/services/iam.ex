defmodule VolcSDK.Services.IAM do
  @moduledoc """
  火山引擎 IAM (身份与访问管理) 服务。

  提供用户、角色、权限等身份管理功能。

  ## 示例

      client = VolcSDK.Client.new(
        access_key_id: "your_key",
        secret_access_key: "your_secret"
      )

      # 列出用户
      {:ok, users} = VolcSDK.Services.IAM.list_users(client)

      # 创建用户
      {:ok, user} = VolcSDK.Services.IAM.create_user(client, "username", "显示名称")

      # 获取用户信息
      {:ok, user} = VolcSDK.Services.IAM.get_user(client, "username")

      # 删除用户
      {:ok, _} = VolcSDK.Services.IAM.delete_user(client, "username")
  """

  alias VolcSDK.Client

  @service "iam"
  @version "2018-01-01"

  @doc """
  列出所有用户。

  ## 参数

  - `client` - 客户端配置
  - `opts` - 可选参数
    - `:limit` - 返回结果数量限制
    - `:offset` - 偏移量

  ## 示例

      {:ok, users} = VolcSDK.Services.IAM.list_users(client)
      {:ok, users} = VolcSDK.Services.IAM.list_users(client, limit: 10, offset: 0)
  """
  @spec list_users(Client.t(), keyword()) :: VolcSDK.response()
  def list_users(%Client{} = client, opts \\ []) do
    params =
      opts
      |> Enum.into(%{})
      |> Map.new(fn {k, v} -> {to_string(k) |> Macro.camelize(), v} end)

    VolcSDK.request(client,
      service: @service,
      action: "ListUsers",
      version: @version,
      params: params
    )
  end

  @doc """
  获取用户信息。

  ## 参数

  - `client` - 客户端配置
  - `user_name` - 用户名

  ## 示例

      {:ok, user} = VolcSDK.Services.IAM.get_user(client, "testuser")
  """
  @spec get_user(Client.t(), String.t()) :: VolcSDK.response()
  def get_user(%Client{} = client, user_name) do
    VolcSDK.request(client,
      service: @service,
      action: "GetUser",
      version: @version,
      params: %{"UserName" => user_name}
    )
  end

  @doc """
  创建用户。

  ## 参数

  - `client` - 客户端配置
  - `user_name` - 用户名
  - `display_name` - 显示名称（可选）
  - `opts` - 其他可选参数
    - `:description` - 用户描述
    - `:email` - 邮箱
    - `:mobile_phone` - 手机号

  ## 示例

      {:ok, user} = VolcSDK.Services.IAM.create_user(client, "testuser", "测试用户")

      {:ok, user} = VolcSDK.Services.IAM.create_user(
        client,
        "testuser",
        "测试用户",
        description: "这是一个测试用户",
        email: "test@example.com"
      )
  """
  @spec create_user(Client.t(), String.t(), String.t() | nil, keyword()) :: VolcSDK.response()
  def create_user(%Client{} = client, user_name, display_name \\ nil, opts \\ []) do
    params =
      %{"UserName" => user_name}
      |> maybe_put("DisplayName", display_name)
      |> merge_opts(opts)

    VolcSDK.request(client,
      service: @service,
      action: "CreateUser",
      version: @version,
      params: params
    )
  end

  @doc """
  更新用户信息。

  ## 参数

  - `client` - 客户端配置
  - `user_name` - 用户名
  - `opts` - 更新参数
    - `:new_user_name` - 新用户名
    - `:display_name` - 显示名称
    - `:description` - 描述
    - `:email` - 邮箱
    - `:mobile_phone` - 手机号

  ## 示例

      {:ok, user} = VolcSDK.Services.IAM.update_user(
        client,
        "testuser",
        display_name: "新的显示名称"
      )
  """
  @spec update_user(Client.t(), String.t(), keyword()) :: VolcSDK.response()
  def update_user(%Client{} = client, user_name, opts) do
    params =
      %{"UserName" => user_name}
      |> merge_opts(opts)

    VolcSDK.request(client,
      service: @service,
      action: "UpdateUser",
      version: @version,
      params: params
    )
  end

  @doc """
  删除用户。

  ## 参数

  - `client` - 客户端配置
  - `user_name` - 用户名

  ## 示例

      {:ok, _} = VolcSDK.Services.IAM.delete_user(client, "testuser")
  """
  @spec delete_user(Client.t(), String.t()) :: VolcSDK.response()
  def delete_user(%Client{} = client, user_name) do
    VolcSDK.request(client,
      service: @service,
      action: "DeleteUser",
      version: @version,
      params: %{"UserName" => user_name}
    )
  end

  # 私有辅助函数

  defp maybe_put(map, _key, nil), do: map
  defp maybe_put(map, key, value), do: Map.put(map, key, value)

  defp merge_opts(params, opts) do
    opts
    |> Enum.into(%{})
    |> Map.new(fn {k, v} -> {to_string(k) |> Macro.camelize(), v} end)
    |> Map.merge(params)
  end
end

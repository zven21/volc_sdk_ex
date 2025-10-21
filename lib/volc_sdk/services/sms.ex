defmodule VolcSDK.Services.SMS do
  @moduledoc """
  火山引擎短信服务。

  提供短信发送、模板管理等功能。

  ## 配置

  在使用前需要配置短信账号和签名：

      config :volc_sdk_ex, VolcSDK.Services.SMS,
        sms_account: "your_sms_account",
        sign_name: "your_sign_name"

  ## 示例

      client = VolcSDK.Client.new(
        access_key_id: "your_key",
        secret_access_key: "your_secret"
      )

      # 发送验证码短信
      {:ok, :sent} = VolcSDK.Services.SMS.send_code(
        client,
        "13800138000",
        "1234",
        template_id: "ST_xxx"
      )

      # 发送模板短信
      {:ok, result} = VolcSDK.Services.SMS.send_template_sms(
        client,
        phone_numbers: "13800138000",
        template_id: "ST_xxx",
        template_param: %{"code" => "1234"}
      )

  ## 参考文档

  - [火山引擎短信服务](https://www.volcengine.com/docs/6361/1205061)
  """

  require Logger
  alias VolcSDK.Client

  @service "volcSMS"
  @version "2020-01-01"
  @host "sms.volcengineapi.com"

  @doc """
  发送验证码短信。

  这是一个便捷方法，用于快速发送验证码。

  ## 参数

  - `client` - 客户端配置
  - `mobile` - 手机号
  - `code` - 验证码
  - `opts` - 配置选项
    - `:template_id` - 模板 ID（必需）
    - `:sms_account` - 短信账号（可选，优先从配置读取）
    - `:sign_name` - 签名名称（可选，优先从配置读取）
    - `:template_param_key` - 模板参数键名，默认 "code"

  ## 示例

      {:ok, :sent} = VolcSDK.Services.SMS.send_code(
        client,
        "13800138000",
        "1234",
        template_id: "ST_xxx",
        sms_account: "xxx",
        sign_name: "某某科技"
      )

  ## 返回

  - `{:ok, :sent}` - 发送成功
  - `{:error, reason}` - 发送失败
  """
  @spec send_code(Client.t(), String.t(), String.t(), keyword()) ::
          {:ok, :sent} | {:error, term()}
  def send_code(%Client{} = client, mobile, code, opts) do
    template_id = Keyword.fetch!(opts, :template_id)
    param_key = Keyword.get(opts, :template_param_key, "code")

    send_template_sms(client,
      phone_numbers: mobile,
      template_id: template_id,
      template_param: %{param_key => code},
      sms_account: Keyword.get(opts, :sms_account),
      sign_name: Keyword.get(opts, :sign_name)
    )
  end

  @doc """
  发送模板短信。

  ## 参数

  - `client` - 客户端配置
  - `opts` - 请求参数
    - `:phone_numbers` - 手机号，可以是单个号码或多个号码（逗号分隔）
    - `:template_id` - 模板 ID
    - `:template_param` - 模板参数 map
    - `:sms_account` - 短信账号（可选）
    - `:sign_name` - 签名名称（可选）

  ## 示例

      # 发送给单个号码
      {:ok, result} = VolcSDK.Services.SMS.send_template_sms(
        client,
        phone_numbers: "13800138000",
        template_id: "ST_xxx",
        template_param: %{"name" => "张三", "code" => "1234"}
      )

      # 发送给多个号码
      {:ok, result} = VolcSDK.Services.SMS.send_template_sms(
        client,
        phone_numbers: "13800138000,13800138001",
        template_id: "ST_xxx",
        template_param: %{"code" => "1234"}
      )

  ## 返回

  成功返回示例：
      {:ok, %{
        "ResponseMetadata" => %{
          "RequestId" => "202501141234567890",
          "Action" => "SendSms",
          "Version" => "2020-01-01"
        },
        "Result" => %{
          "MessageID" => ["msg123456"]
        }
      }}

  失败返回示例：
      {:error, %VolcSDK.Error{
        type: :api_error,
        message: "手机号格式错误",
        details: %{...}
      }}
  """
  @spec send_template_sms(Client.t(), keyword()) :: {:ok, map()} | {:error, term()}
  def send_template_sms(%Client{} = client, opts) do
    phone_numbers = Keyword.fetch!(opts, :phone_numbers)
    template_id = Keyword.fetch!(opts, :template_id)
    template_param = Keyword.fetch!(opts, :template_param)

    sms_account = get_config(:sms_account, opts)
    sign_name = get_config(:sign_name, opts)

    params = %{
      "SmsAccount" => sms_account,
      "Sign" => sign_name,
      "TemplateID" => template_id,
      "TemplateParam" => Jason.encode!(template_param),
      "PhoneNumbers" => phone_numbers
    }

    body = Jason.encode!(params)

    # SMS 服务使用自定义的 endpoint
    custom_client = %{client | endpoint: @host, region: "cn-beijing"}

    case request_sms(custom_client, "SendSms", body) do
      {:ok, response} ->
        handle_sms_response(response, phone_numbers)

      {:error, _} = error ->
        Logger.error("火山引擎短信发送失败: #{inspect(error)}, mobile: #{phone_numbers}")
        error
    end
  end

  @doc """
  批量发送个性化短信。

  ## 参数

  - `client` - 客户端配置
  - `messages` - 消息列表，每个元素是一个 map：
    - `:phone_number` - 手机号
    - `:template_param` - 该手机号的模板参数
  - `opts` - 配置选项
    - `:template_id` - 模板 ID
    - `:sms_account` - 短信账号（可选）
    - `:sign_name` - 签名名称（可选）

  ## 示例

      messages = [
        %{phone_number: "13800138000", template_param: %{"name" => "张三", "code" => "1234"}},
        %{phone_number: "13800138001", template_param: %{"name" => "李四", "code" => "5678"}}
      ]

      {:ok, result} = VolcSDK.Services.SMS.send_batch_sms(
        client,
        messages,
        template_id: "ST_xxx"
      )
  """
  @spec send_batch_sms(Client.t(), list(map()), keyword()) :: {:ok, map()} | {:error, term()}
  def send_batch_sms(%Client{} = client, messages, opts) do
    template_id = Keyword.fetch!(opts, :template_id)
    sms_account = get_config(:sms_account, opts)
    sign_name = get_config(:sign_name, opts)

    # 构建批量发送参数
    message_list =
      Enum.map(messages, fn msg ->
        %{
          "PhoneNumber" => msg.phone_number,
          "TemplateParam" => Jason.encode!(msg.template_param)
        }
      end)

    params = %{
      "SmsAccount" => sms_account,
      "Sign" => sign_name,
      "TemplateID" => template_id,
      "MessageList" => message_list
    }

    body = Jason.encode!(params)

    custom_client = %{client | endpoint: @host, region: "cn-beijing"}
    request_sms(custom_client, "SendBatchSms", body)
  end

  # 私有函数

  defp request_sms(%Client{} = client, action, body) do
    VolcSDK.request(client,
      service: @service,
      action: action,
      version: @version,
      body: body,
      headers: [{"content-type", "application/json"}]
    )
  end

  defp get_config(key, opts) do
    case Keyword.get(opts, key) do
      nil ->
        config = Application.get_env(:volc_sdk_ex, __MODULE__, [])

        Keyword.get(config, key) ||
          raise ArgumentError, """
          缺少必需的配置项: #{key}

          请通过以下方式之一配置：

          1. 函数参数：
             VolcSDK.Services.SMS.send_code(client, mobile, code,
               template_id: "xxx",
               #{key}: "your_value"
             )

          2. 应用配置（config/config.exs）：
             config :volc_sdk_ex, VolcSDK.Services.SMS,
               sms_account: "your_account",
               sign_name: "your_sign"
          """

      value ->
        value
    end
  end

  defp handle_sms_response(%{"ResponseMetadata" => metadata} = response, phone_numbers) do
    case metadata do
      %{"Error" => error} ->
        Logger.error("""
        火山引擎短信发送失败:
        Mobile: #{phone_numbers}
        Code: #{error["Code"]}
        Message: #{error["Message"]}
        RequestId: #{metadata["RequestId"]}
        """)

        {:error,
         VolcSDK.Error.api_error(400, %{
           "code" => error["Code"],
           "message" => error["Message"]
         })}

      _ ->
        case response do
          %{"Result" => result} ->
            Logger.info("""
            短信发送成功:
            Mobile: #{phone_numbers}
            MessageID: #{inspect(result["MessageID"])}
            RequestId: #{metadata["RequestId"]}
            """)

            {:ok, :sent}

          _ ->
            Logger.warning("火山引擎返回了未知格式的成功响应: #{inspect(response)}")
            {:ok, :sent}
        end
    end
  end

  defp handle_sms_response(response, phone_numbers) do
    Logger.error("火山引擎返回了意外的响应格式: #{inspect(response)}, mobile: #{phone_numbers}")
    {:error, VolcSDK.Error.decode_error("unexpected_response", response: response)}
  end
end

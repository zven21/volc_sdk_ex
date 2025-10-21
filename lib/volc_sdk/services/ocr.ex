defmodule VolcSDK.Services.OCR do
  @moduledoc """
  火山引擎 OCR (光学字符识别) 服务。

  提供各类证照识别、文字识别等功能。

  ## 示例

      client = VolcSDK.Client.new(
        access_key_id: "your_key",
        secret_access_key: "your_secret"
      )

      # 识别营业执照
      {:ok, license} = VolcSDK.Services.OCR.scan_license(
        client,
        "https://example.com/license.jpg"
      )

      # 通用 OCR 识别
      {:ok, result} = VolcSDK.Services.OCR.general_ocr(
        client,
        image_url: "https://example.com/image.jpg"
      )
  """

  alias VolcSDK.Client

  @service "cv"
  @version "2020-08-26"
  @host "visual.volcengineapi.com"

  @doc """
  识别营业执照。

  ## 参数

  - `client` - 客户端配置
  - `image_url` - 营业执照图片 URL
  - `opts` - 可选参数
    - `:version` - 识别版本，默认 "v2"

  ## 返回

  返回包含营业执照信息的 map：
  - `:license_name` - 企业名称
  - `:credit_code` - 统一社会信用代码
  - `:legal_person` - 法定代表人
  - `:license_address` - 注册地址
  - `:registered_capital` - 注册资本
  - `:registration_date` - 成立日期
  - `:approval_date` - 核准日期
  - `:business_scope` - 经营范围
  - `:license_type` - 企业类型
  - `:valid_period` - 营业期限

  ## 示例

      {:ok, license} = VolcSDK.Services.OCR.scan_license(
        client,
        "https://example.com/license.jpg"
      )

      # 返回示例:
      # %{
      #   license_name: "某某科技有限公司",
      #   credit_code: "91130408MADPNA1F55",
      #   legal_person: "张三",
      #   license_address: "北京市朝阳区...",
      #   registered_capital: "伍拾万元整",
      #   registration_date: "2024年06月27日",
      #   approval_date: "2024年06月27日",
      #   business_scope: "技术服务、技术开发...",
      #   license_type: "有限责任公司（自然人投资或控股）",
      #   valid_period: ""
      # }
  """
  @spec scan_license(Client.t(), String.t(), keyword()) :: {:ok, map()} | {:error, term()}
  def scan_license(%Client{} = client, image_url, opts \\ []) do
    version = Keyword.get(opts, :version, "v2")
    body = "image_url=#{image_url}&version=#{version}"

    case request_ocr(client, "OcrClueLicense", body, "application/x-www-form-urlencoded") do
      {:ok, response} ->
        {:ok, parse_license_response(response)}

      {:error, _} = error ->
        error
    end
  end

  @doc """
  通用 OCR 识别。

  ## 参数

  - `client` - 客户端配置
  - `opts` - 请求参数
    - `:image_url` - 图片 URL（与 image_base64 二选一）
    - `:image_base64` - Base64 编码的图片（与 image_url 二选一）
    - `:scene` - 识别场景，可选值：general（通用）、accurate（高精度）

  ## 示例

      # 使用图片 URL
      {:ok, result} = VolcSDK.Services.OCR.general_ocr(
        client,
        image_url: "https://example.com/image.jpg"
      )

      # 使用 Base64 编码
      {:ok, result} = VolcSDK.Services.OCR.general_ocr(
        client,
        image_base64: "base64_string..."
      )
  """
  @spec general_ocr(Client.t(), keyword()) :: {:ok, map()} | {:error, term()}
  def general_ocr(%Client{} = client, opts) do
    params = build_ocr_params(opts)
    body = URI.encode_query(params)

    request_ocr(client, "OcrNormal", body, "application/x-www-form-urlencoded")
  end

  @doc """
  身份证识别。

  ## 参数

  - `client` - 客户端配置
  - `image_url` - 身份证图片 URL
  - `opts` - 可选参数
    - `:side` - 正反面，"front" 或 "back"

  ## 示例

      {:ok, id_card} = VolcSDK.Services.OCR.scan_id_card(
        client,
        "https://example.com/id_card.jpg",
        side: "front"
      )
  """
  @spec scan_id_card(Client.t(), String.t(), keyword()) :: {:ok, map()} | {:error, term()}
  def scan_id_card(%Client{} = client, image_url, opts \\ []) do
    side = Keyword.get(opts, :side, "front")
    body = "image_url=#{image_url}&side=#{side}"

    request_ocr(client, "OcrIdCard", body, "application/x-www-form-urlencoded")
  end

  @doc """
  银行卡识别。

  ## 参数

  - `client` - 客户端配置
  - `image_url` - 银行卡图片 URL

  ## 示例

      {:ok, bank_card} = VolcSDK.Services.OCR.scan_bank_card(
        client,
        "https://example.com/bank_card.jpg"
      )
  """
  @spec scan_bank_card(Client.t(), String.t()) :: {:ok, map()} | {:error, term()}
  def scan_bank_card(%Client{} = client, image_url) do
    body = "image_url=#{image_url}"
    request_ocr(client, "OcrBankCard", body, "application/x-www-form-urlencoded")
  end

  # 私有函数

  defp request_ocr(%Client{} = client, action, body, content_type) do
    # OCR 服务使用自定义的 endpoint
    custom_client = %{client | endpoint: @host}

    VolcSDK.request(custom_client,
      service: @service,
      action: action,
      version: @version,
      body: body,
      headers: [{"content-type", content_type}]
    )
  end

  defp build_ocr_params(opts) do
    params = %{}

    params =
      case Keyword.get(opts, :image_url) do
        nil -> params
        url -> Map.put(params, "image_url", url)
      end

    params =
      case Keyword.get(opts, :image_base64) do
        nil -> params
        base64 -> Map.put(params, "image_base64", base64)
      end

    params =
      case Keyword.get(opts, :scene) do
        nil -> params
        scene -> Map.put(params, "scene", scene)
      end

    params
  end

  defp parse_license_response(response) do
    license_main = get_in(response, ["data", "license_main"]) || %{}

    %{
      license_name: get_in(license_main, ["name", "val"]),
      credit_code: get_in(license_main, ["credit_code", "val"]),
      legal_person: get_in(license_main, ["legal_person", "val"]),
      license_address: get_in(license_main, ["address", "val"]),
      registered_capital: get_in(license_main, ["registered_capital", "val"]),
      registration_date: get_in(license_main, ["registration_date", "val"]),
      approval_date: get_in(license_main, ["approval_date", "val"]),
      business_scope: get_in(license_main, ["business_scope", "val"]),
      license_type: get_in(license_main, ["type", "val"]),
      valid_period: get_in(license_main, ["valid_period", "val"])
    }
  end
end

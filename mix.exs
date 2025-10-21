defmodule VolcSDK.MixProject do
  use Mix.Project

  @version "0.1.0"
  @source_url "https://github.com/zven21/volc_sdk_ex"

  def project do
    [
      app: :volc_sdk_ex,
      version: @version,
      elixir: "~> 1.14",
      start_permanent: Mix.env() == :prod,
      deps: deps(),
      description: description(),
      package: package(),
      docs: docs(),
      name: "VolcSDK",
      source_url: @source_url
    ]
  end

  def application do
    [
      extra_applications: [:logger, :crypto]
    ]
  end

  defp deps do
    [
      # HTTP Client
      {:tesla, "~> 1.8"},
      {:hackney, "~> 1.18"},

      # JSON
      {:jason, "~> 1.4"},

      # Documentation
      {:ex_doc, "~> 0.31", only: :dev, runtime: false},

      # Code Quality
      {:credo, "~> 1.7", only: [:dev, :test], runtime: false},
      {:dialyxir, "~> 1.4", only: [:dev], runtime: false},

      # Testing
      {:mox, "~> 1.0", only: :test}
    ]
  end

  defp description do
    """
    火山引擎 Elixir SDK - Volcengine SDK for Elixir.
    支持火山引擎各项服务的 API 调用，包括签名认证、HTTP 请求等核心功能。
    """
  end

  defp package do
    [
      name: "volc_sdk_ex",
      files: ~w(lib .formatter.exs mix.exs README.md LICENSE CHANGELOG.md),
      licenses: ["MIT"],
      links: %{
        "GitHub" => @source_url
      }
    ]
  end

  defp docs do
    [
      main: "readme",
      extras: ["README.md", "CHANGELOG.md"],
      source_ref: "v#{@version}",
      source_url: @source_url
    ]
  end
end

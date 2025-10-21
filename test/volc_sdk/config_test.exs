defmodule VolcSDK.ConfigTest do
  use ExUnit.Case
  alias VolcSDK.Config

  describe "load/1" do
    test "从参数加载配置" do
      config =
        Config.load(
          access_key_id: "test_key",
          secret_access_key: "test_secret",
          region: "cn-beijing"
        )

      assert Keyword.get(config, :access_key_id) == "test_key"
      assert Keyword.get(config, :secret_access_key) == "test_secret"
      assert Keyword.get(config, :region) == "cn-beijing"
    end

    test "参数优先级高于应用配置" do
      # 假设应用配置存在
      config =
        Config.load(
          access_key_id: "override_key",
          secret_access_key: "override_secret"
        )

      assert Keyword.get(config, :access_key_id) == "override_key"
      assert Keyword.get(config, :secret_access_key) == "override_secret"
    end

    test "缺少必需配置时抛出错误" do
      # 清除应用配置和环境变量
      original_env =
        for key <- ["VOLC_ACCESS_KEY_ID", "VOLC_SECRET_ACCESS_KEY"],
            value = System.get_env(key),
            do: {key, value}

      for {key, _} <- original_env, do: System.delete_env(key)

      # 清除应用配置
      original_config = Application.get_all_env(:volc_sdk_ex)
      Application.delete_env(:volc_sdk_ex, :access_key_id)
      Application.delete_env(:volc_sdk_ex, :secret_access_key)

      try do
        assert_raise ArgumentError, fn ->
          Config.load([])
        end
      after
        # 恢复
        for {key, value} <- original_env, do: System.put_env(key, value)

        for {key, value} <- original_config do
          Application.put_env(:volc_sdk_ex, key, value)
        end
      end
    end
  end

  describe "from_env/0" do
    setup do
      # 保存原始环境变量
      original_key = System.get_env("VOLC_ACCESS_KEY_ID")
      original_secret = System.get_env("VOLC_SECRET_ACCESS_KEY")

      on_exit(fn ->
        # 恢复原始环境变量
        if original_key, do: System.put_env("VOLC_ACCESS_KEY_ID", original_key)
        if original_secret, do: System.put_env("VOLC_SECRET_ACCESS_KEY", original_secret)
      end)

      :ok
    end

    test "从环境变量加载配置" do
      System.put_env("VOLC_ACCESS_KEY_ID", "env_key")
      System.put_env("VOLC_SECRET_ACCESS_KEY", "env_secret")

      config = Config.from_env()

      assert Keyword.get(config, :access_key_id) == "env_key"
      assert Keyword.get(config, :secret_access_key) == "env_secret"
    end
  end
end

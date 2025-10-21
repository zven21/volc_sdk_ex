.PHONY: help test format lint dialyzer deps clean docs install

help: ## 显示帮助信息
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-15s\033[0m %s\n", $$1, $$2}'

install: ## 安装依赖
	mix deps.get

deps: install ## 安装依赖（别名）

test: ## 运行测试
	mix test

test.watch: ## 监听模式运行测试
	mix test.watch

format: ## 格式化代码
	mix format

format.check: ## 检查代码格式
	mix format --check-formatted

lint: ## 运行代码检查
	mix credo --strict

dialyzer: ## 运行类型检查
	mix dialyzer

compile: ## 编译项目
	mix compile --warnings-as-errors

docs: ## 生成文档
	mix docs

docs.open: docs ## 生成并打开文档
	open doc/index.html

clean: ## 清理构建产物
	mix clean
	rm -rf _build deps doc

ci: format.check lint test ## 运行 CI 检查

release: ## 准备发布
	@echo "确保更新了 CHANGELOG.md"
	@echo "确保更新了版本号"
	mix hex.build
	@echo "运行 'mix hex.publish' 来发布"

.DEFAULT_GOAL := help


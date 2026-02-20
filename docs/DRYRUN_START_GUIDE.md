# Freqtrade DryRun 实操指南 - 币安市场

## 📋 目录

1. [前置准备](#前置准备)
2. [环境配置](#环境配置)
3. [币安 API 密钥配置](#币安-api-密钥配置)
4. [策略文件说明](#策略文件说明)
5. [下载历史数据](#下载历史数据)
6. [回测验证策略](#回测验证策略)
7. [启动 DryRun 模拟交易](#启动-dryrun-模拟交易)
8. [监控和管理](#监控和管理)
9. [常用命令速查](#常用命令速查)
10. [故障排查](#故障排查)

---

## 前置准备

### 系统要求

- Python >= 3.11
- 至少 2GB 内存
- 稳定的网络连接
- 准确的系统时间（建议启用 NTP 同步）

### 必备知识

- 基本的命令行操作
- 了解加密货币交易基础（K 线、交易对等）

---

## 环境配置

### 1. 检查 Freqtrade 安装

```bash
cd /Users/jazzash/Data/Mfashion/freqtrade
freqtrade --version
```

预期输出类似：`freqtrade 2026.1`

### 2. 配置文件结构

你的项目已包含以下关键目录：

```
freqtrade/
├── user_data/
│   ├── config.json              # 主配置文件
│   ├── strategies/              # 策略文件目录
│   ├── data/                    # 历史数据存储
│   ├── backtest_results/        # 回测结果
│   └── logs/                    # 运行日志
```

---

## 币安 API 密钥配置

### 第一步：获取币安 API 密钥

1. 登录币安官网 https://www.binance.com
2. 进入「API 管理」页面
3. 点击「创建 API」
4. 设置标签并完成验证

### 第二步：配置 API 权限（重要！）

```
✅ 启用现货交易 (Spot & Margin Trading)
✅ 启用读取权限 (Enable Reading)
❌ 禁用提现权限 (Disable Withdrawals)  <- 安全考虑，DryRun 不需要
```

### 第三步：IP 白名单（强烈推荐）

```
在 API 设置中添加你的 IP 地址
查看你的 IP：curl ifconfig.me
```

### 第四步：更新配置文件

编辑 `user_data/config.json`，填入你的 API 密钥：

```json
{
    "exchange": {
        "name": "binance",
        "key": "你的币安API Key",
        "secret": "你的币安API Secret"
    }
}
```

### 第五步：验证 API 连接

```bash
freqtrade list-markets --exchange binance
```

如果成功，你会看到币安支持的所有交易对列表。

---

## 策略文件说明

### 示例策略：SimpleRSIStrategy.py

这是为你准备的学习用策略，特点：

- **简洁明了**：仅使用 RSI 指标
- **易于理解**：清晰的买卖逻辑
- **可执行**：直接可用于 DryRun

### 策略核心逻辑

```python
# 买入条件
RSI < 30 (超卖) + 成交量 > 0

# 卖出条件
RSI > 70 (超买) + 成交量 > 0

# 止损设置
亏损达到 -5%

# 止盈设置
持有 60 分钟收益 1%
持有 30 分钟收益 2%
即时收益 3%
```

### 技术指标解读

| 指标 | 用途 | 数值含义 |
|------|------|----------|
| RSI | 相对强弱指数 | <30 超卖（可能反弹），>70 超买（可能回落） |
| Volume | 成交量 | >0 表示有交易活动 |
| Stoploss | 止损 | -5% 亏损时自动卖出 |
| ROI | 止盈 | 达到目标收益时自动卖出 |

---

## 下载历史数据

### 为什么需要历史数据？

1. 回测需要历史价格数据
2. 计算技术指标需要历史数据
3. DryRun 启动时也会加载历史数据

### 下载命令

```bash
# 下载 BTC/USDT 的 5 分钟 K 线数据，最近 30 天
freqtrade download-data \
  --exchange binance \
  --pairs BTC/USDT ETH/USDT \
  --timeframes 5m \
  --days 30

# 下载更多交易对的数据
freqtrade download-data \
  --exchange binance \
  --pairs BTC/USDT ETH/USDT BNB/USDT SOL/USDT DOGE/USDT \
  --timeframes 5m \
  --days 30
```

### 验证数据下载

```bash
freqtrade list-data --exchange binance
```

---

## 回测验证策略

### 回测的目的

回测可以在几分钟内验证策略在历史数据上的表现，让你了解：
- 策略是否会产生交易信号
- 预期收益率和风险
- 需要优化的参数

### 执行回测

```bash
freqtrade backtesting \
  --strategy SimpleRSIStrategy \
  --config user_data/config.json \
  --timeframe 5m \
  --timerange 20250101-20250131
```

### 回测结果解读

回测完成后，你会看到类似输出：

```
======================================== RESULT BACKTESTING REPORT ========================================
| Pair           |   Buy Count |   Avg Profit % |   Cum Profit % |   Tot Profit USDT |   Avg Duration |
|----------------|-------------|---------------|----------------|------------------|----------------|
| BTC/USDT       |          10 |          2.5% |          25.0% |             25.00 |         45 min |
| ETH/USDT       |           8 |          1.8% |          14.4% |             14.40 |         38 min |
| TOTAL RESULT   |          18 |          2.2% |          39.4% |             39.40 |         42 min |
=========================================================================================================
```

关键指标说明：

| 指标 | 说明 |
|------|------|
| Buy Count | 买入次数 |
| Avg Profit % | 平均单笔收益 |
| Cum Profit % | 累计收益率 |
| Avg Duration | 平均持仓时间 |

---

## 启动 DryRun 模拟交易

### 什么是 DryRun？

DryRun（模拟运行）使用实时市场价格，但**不执行真实交易**，所有交易都是模拟的。这是验证策略的最佳方式。

### 启动 DryRun

```bash
# 基本启动命令
freqtrade trade \
  --strategy SimpleRSIStrategy \
  --config user_data/config.json

# 指定策略文件路径（如果需要）
freqtrade trade \
  --strategy SimpleRSIStrategy \
  --strategy-path user_data/strategies/ \
  --config user_data/config.json

# 后台运行（推荐）
nohup freqtrade trade \
  --strategy SimpleRSIStrategy \
  --config user_data/config.json \
  > user_data/logs/dryrun.log 2>&1 &
```

### 预期输出

启动成功后，你会看到：

```
2025-02-20 10:00:00 - freqtrade - INFO -
Configuration...
2025-02-20 10:00:00 - freqtrade.exchange.exchange - INFO -
Using Exchange "Binance"
2025-02-20 10:00:00 - freqtrade.strategy.hyper - INFO -
Running with Strategy 'SimpleRSIStrategy'
2025-02-20 10:00:00 - freqtrade - INFO -
Dry run is enabled. Using wallet simulation: DryRun Wallet
Starting wallet with 1000 USDT...
```

### DryRun 配置关键参数

确保 `config.json` 中以下设置正确：

```json
{
    "dry_run": true,              // 必须！
    "dry_run_wallet": 1000,       // 模拟初始资金
    "max_open_trades": 3,         // 最大同时持仓数
    "stake_amount": 100,          // 单笔交易金额
    "stake_currency": "USDT"      // 基础货币
}
```

---

## 监控和管理

### 查看实时状态

```bash
# 查看当前持仓
freqtrade show-trades --config user_data/config.json

# 查看利润统计
freqtrade profit --config user_data/config.json

# 查看每对交易对的表现
freqtrade performance --config user_data/config.json
```

### 启用 Telegram 通知（推荐）

#### 配置 Telegram Bot

1. 在 Telegram 中搜索 @BotFather
2. 发送 `/newbot` 创建新机器人
3. 获取 bot token
4. 搜索 @userinfobot 获取你的 chat_id

#### 更新配置文件

```json
{
    "telegram": {
        "enabled": true,
        "token": "你的bot_token",
        "chat_id": "你的chat_id"
    }
}
```

#### Telegram 常用命令

| 命令 | 功能 |
|------|------|
| `/start` | 启动交易机器人 |
| `/stop` | 停止交易机器人 |
| `/status` | 查看当前持仓 |
| `/profit` | 查看利润统计 |
| `/balance` | 查看账户余额 |
| `/help` | 查看所有可用命令 |

### 启用 Web UI 界面

#### 更新配置文件

```json
{
    "api_server": {
        "enabled": true,
        "listen_ip_address": "127.0.0.1",
        "listen_port": 8080,
        "username": "admin",
        "password": "your_secure_password"
    }
}
```

#### 访问 Web UI

1. 启动交易机器人后，访问 http://localhost:8080
2. 使用配置的用户名和密码登录

---

## 常用命令速查

### 数据管理

```bash
# 下载数据
freqtrade download-data --exchange binance --pairs BTC/USDT --timeframes 5m --days 30

# 查看已下载数据
freqtrade list-data --exchange binance

# 删除数据
rm -rf user_data/data/binance/
```

### 回测

```bash
# 基本回测
freqtrade backtesting --strategy SimpleRSIStrategy --config user_data/config.json

# 指定时间范围回测
freqtrade backtesting \
  --strategy SimpleRSIStrategy \
  --config user_data/config.json \
  --timerange 20250101-20250131

# 导出回测结果为 CSV
freqtrade backtesting --export trades --strategy SimpleRSIStrategy --config user_data/config.json
```

### 交易管理

```bash
# 启动 DryRun
freqtrade trade --strategy SimpleRSIStrategy --config user_data/config.json

# 停止交易机器人（在另一个终端）
freqtrade stop --config user_data/config.json

# 查看交易历史
freqtrade show-trades --config user_data/config.json

# 查看策略参数
freqtrade show-config --strategy SimpleRSIStrategy --config user_data/config.json
```

### 参数优化

```bash
# 超参数优化
freqtrade hyperopt \
  --strategy SimpleRSIStrategy \
  --config user_data/config.json \
  --hyperopt-loss SharpeHyperOptLoss \
  --spaces buy sell

# 查看优化结果
freqtrade hyperopt-list --config user_data/config.json

# 查看最佳参数
freqtrade hyperopt-show --config user_data/config.json --best
```

---

## 故障排查

### 问题 1：API 密钥无效

```
Error: Invalid API key
```

**解决方案：**
1. 检查 API key 和 secret 是否正确复制
2. 确认 API 权限是否正确设置
3. 检查 IP 白名单设置

### 问题 2：网络连接问题

```
Error: Connection timeout
```

**解决方案：**
1. 检查网络连接
2. 尝试更换 DNS 为 8.8.8.8 或 1.1.1.1
3. 检查防火墙设置

### 问题 3：数据下载失败

```
Error: No data found for pair BTC/USDT
```

**解决方案：**
1. 确认交易对名称正确（如 BTC/USDT 而不是 BTCUSDT）
2. 检查时间范围是否有效
3. 尝试减少下载天数

### 问题 4：策略无信号

```
No entry signal found for BTC/USDT
```

**解决方案：**
1. 检查策略参数是否过于严格
2. 查看日志了解详细信息
3. 尝试使用回测验证策略逻辑

### 问题 5：日志查看

```bash
# 实时查看日志
tail -f user_data/logs/freqtrade.log

# 查看错误日志
grep ERROR user_data/logs/freqtrade.log

# 查看特定交易对的日志
grep "BTC/USDT" user_data/logs/freqtrade.log
```

---

## 下一步学习

1. **理解技术指标**：深入学习 RSI、MACD、布林带等指标
2. **优化参数**：使用 Hyperopt 优化策略参数
3. **开发新策略**：基于理解编写自己的策略
4. **风险管理**：学习仓位管理、止损策略
5. **高级功能**：探索 FreqAI 机器学习模块

---

## 安全提醒

⚠️ **重要提醒**：

1. **永远先使用 DryRun**：在投入真实资金前，至少 DryRun 运行 1 个月
2. **不要将 API Secret 提交到代码仓库**：使用环境变量或加密存储
3. **定期更换 API 密钥**：每 3-6 个月更换一次
4. **小资金开始**：实盘交易从小资金开始，逐步增加
5. **持续监控**：不要让机器人完全无人值守运行

---

## 支持与帮助

- **官方文档**：https://www.freqtrade.io
- **GitHub Issues**：https://github.com/freqtrade/freqtrade/issues
- **Discord 社区**：https://discord.gg/p7nuUNVfP7

---

祝你学习顺利，量化交易愉快！🚀

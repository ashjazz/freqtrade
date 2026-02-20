# Freqtrade 快速参考卡片

## 🚀 快速启动

### 使用快速启动脚本（推荐）

```bash
# 进入项目目录
cd /Users/jazzash/Data/Mfashion/freqtrade

# 初始化环境（首次运行）
./scripts/quick_start.sh setup

# 下载历史数据
./scripts/quick_start.sh download

# 执行回测
./scripts/quick_start.sh backtest

# 启动 DryRun
./scripts/quick_start.sh start

# 查看状态
./scripts/quick_start.sh status

# 查看利润
./scripts/quick_start.sh profit

# 停止交易
./scripts/quick_start.sh stop
```

## 📊 核心概念

### 技术指标

| 指标 | 全称 | 范围 | 信号 |
|------|------|------|------|
| **RSI** | 相对强弱指数 | 0-100 | <30 超卖，>70 超买 |
| **EMA** | 指数移动平均线 | 价格 | 快上穿慢 = 金叉（买入） |
| **MACD** | 移动平均收敛发散 | 价格 | 柱状图翻红 = 买入信号 |
| **BB** | 布林带 | 价格 | 价格触及下轨 = 超卖 |

### 买卖信号逻辑

```
买入信号：
┌─────────────────────────────────────┐
│ 1. RSI < 30 (超卖反弹)              │
│ 2. EMA快线 > EMA慢线 (趋势向上)     │
│ 3. 成交量 > 最小值 (流动性确认)     │
│ 4. 价格变化 > 0 (上涨确认)          │
└─────────────────────────────────────┘

卖出信号：
┌─────────────────────────────────────┐
│ 1. RSI > 70 (超买回落)              │
│ 2. EMA快线 < EMA慢线 (趋势向下)     │
│ 3. 价格变化 < 0 (下跌确认)          │
└─────────────────────────────────────┘
```

### 止损止盈

```
止损: -5% 亏损时自动卖出

止盈 (动态):
┌──────────┬─────────┐
│ 持有时间  │ 收益目标 │
├──────────┼─────────┤
│ 60 分钟   │  1%     │
│ 30 分钟   │  2%     │
│ 任何时间  │  3%     │
└──────────┴─────────┘
```

## ⚙️ 配置文件速查

### config_dryrun.json 关键参数

```json
{
    "max_open_trades": 3,          // 最大同时持仓数
    "stake_currency": "USDT",      // 基础货币
    "stake_amount": 100,           // 单笔交易金额
    "dry_run": true,               // 模拟交易模式
    "dry_run_wallet": 1000,        // 模拟初始资金
    "exchange": {
        "name": "binance",         // 交易所
        "key": "your_api_key",     // API 密钥
        "secret": "your_secret"    // API 密钥
    }
}
```

### 策略参数

```python
# 在 SimpleRSIStrategy.py 中

buy_rsi = 30        # 买入 RSI 阈值
sell_rsi = 70       # 卖出 RSI 阈值
stoploss = -0.05    # 止损 -5%
minimal_roi = {     # 止盈设置
    "60": 0.01,     # 持有 60 分钟收益 1%
    "30": 0.02,     // 持有 30 分钟收益 2%
    "0": 0.03       // 即时收益 3%
}
```

## 🛠️ 常用命令

### 数据管理

```bash
# 下载 30 天的 5 分钟 K 线数据
freqtrade download-data \
  --exchange binance \
  --pairs BTC/USDT ETH/USDT \
  --timeframes 5m \
  --days 30

# 列出已下载的数据
freqtrade list-data --exchange binance

# 删除数据
rm -rf user_data/data/binance/
```

### 回测

```bash
# 基本回测
freqtrade backtesting \
  --strategy SimpleRSIStrategy \
  --config user_data/config_dryrun.json

# 指定时间范围回测
freqtrade backtesting \
  --strategy SimpleRSIStrategy \
  --config user_data/config_dryrun.json \
  --timerange 20250120-20250220

# 导出回测结果
freqtrade backtesting \
  --export trades \
  --strategy SimpleRSIStrategy \
  --config user_data/config_dryrun.json
```

### 交易管理

```bash
# 启动 DryRun
freqtrade trade \
  --strategy SimpleRSIStrategy \
  --config user_data/config_dryrun.json

# 后台运行
nohup freqtrade trade \
  --strategy SimpleRSIStrategy \
  --config user_data/config_dryrun.json \
  > user_data/logs/dryrun.log 2>&1 &

# 停止交易机器人
freqtrade stop --config user_data/config_dryrun.json

# 强制停止
pkill -f "freqtrade trade"
```

### 状态查询

```bash
# 查看当前持仓
freqtrade show-trades --config user_data/config_dryrun.json

# 查看利润统计
freqtrade profit --config user_data/config_dryrun.json

# 查看性能分析
freqtrade performance --config user_data/config_dryrun.json

# 查看账户余额
freqtrade balance --config user_data/config_dryrun.json
```

## 🔍 故障排查

### 常见错误及解决

| 错误 | 解决方案 |
|------|----------|
| `Invalid API key` | 检查 API 密钥是否正确 |
| `Connection timeout` | 检查网络连接 |
| `No data found` | 检查交易对名称是否正确 |
| `No entry signal` | 放宽策略参数 |
| `Permission denied` | `chmod +x scripts/quick_start.sh` |

### 日志查看

```bash
# 实时查看日志
tail -f user_data/logs/freqtrade.log

# 查看错误日志
grep ERROR user_data/logs/freqtrade.log

# 查看特定交易对
grep "BTC/USDT" user_data/logs/freqtrade.log
```

## 📈 学习进阶

### 修改策略参数

1. 编辑策略文件：
```bash
vim user_data/strategies/SimpleRSIStrategy.py
```

2. 修改参数：
```python
buy_rsi = 25  # 更激进的买入信号
sell_rsi = 75  # 更保守的卖出信号
stoploss = -0.03  # 更紧的止损
```

3. 重新回测验证：
```bash
./scripts/quick_start.sh backtest
```

### 添加新指标

在 `populate_indicators` 方法中添加：
```python
# 添加 MACD 指标
macd = ta.MACD(dataframe)
dataframe["macd"] = macd["macd"]
dataframe["macdsignal"] = macd["macdsignal"]
```

### 启用 Telegram 通知

1. 在 config_dryrun.json 中设置：
```json
{
    "telegram": {
        "enabled": true,
        "token": "your_bot_token",
        "chat_id": "your_chat_id"
    }
}
```

2. 在 Telegram 中使用命令：
```
/start    - 启动
/status   - 状态
/profit   - 利润
/help     - 帮助
```

## 📁 目录结构

```
freqtrade/
├── user_data/
│   ├── config_dryrun.json        # 主配置文件
│   ├── strategies/
│   │   └── SimpleRSIStrategy.py  # 策略文件
│   ├── data/                     # 历史数据
│   ├── logs/                     # 运行日志
│   └── backtest_results/         # 回测结果
├── scripts/
│   └── quick_start.sh            # 快速启动脚本
└── docs/
    ├── DRYRUN_START_GUIDE.md     # 详细学习指南
    └── QUICK_REFERENCE.md        # 本文件
```

## 💡 最佳实践

1. **先回测，后实盘**：任何修改都要先回测验证
2. **保持 DryRun**：至少 DryRun 一个月再考虑实盘
3. **小步迭代**：每次只修改一个参数
4. **记录日志**：记录每次修改的原因和效果
5. **风险管理**：不要全仓，设置合理的止损

## 📞 获取帮助

- **官方文档**：https://www.freqtrade.io
- **GitHub Issues**：https://github.com/freqtrade/freqtrade/issues
- **Discord 社区**：https://discord.gg/p7nuUNVfP7

---

祝你学习顺利！🎉

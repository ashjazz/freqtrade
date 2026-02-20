# Freqtrade 日志快速参考

## 🚀 快速开始

### 实时监控交易
```bash
./scripts/quick_start.sh log-analyze live
```

### 生成复盘报告
```bash
./scripts/quick_start.sh review
```

---

## 📊 日志分析命令

### 日志摘要
```bash
./scripts/quick_start.sh log-analyze summary
```

### 交易信号分析
```bash
./scripts/quick_start.sh log-analyze trades
```

### 错误分析
```bash
./scripts/quick_start.sh log-analyze errors
```

### 特定交易对分析
```bash
./scripts/quick_start.sh log-analyze pair BTC/USDT
```

### 今天的日志
```bash
./scripts/quick_start.sh log-analyze today
```

### 最近的日志
```bash
./scripts/quick_start.sh log-analyze recent 100
```

### 搜索日志
```bash
./scripts/quick_start.sh log-analyze search "ERROR"
```

### 统计信息
```bash
./scripts/quick_start.sh log-analyze stats
```

### 性能分析
```bash
./scripts/quick_start.sh log-analyze performance
```

### 清理旧日志
```bash
./scripts/quick_start.sh log-analyze cleanup
```

---

## 📈 复盘分析命令

### 完整报告
```bash
./scripts/quick_start.sh review full
```

### 交易数据
```bash
./scripts/quick_start.sh review trades
```

### 按交易对分析
```bash
./scripts/quick_start.sh review pairs
```

### 按时间分析
```bash
./scripts/quick_start.sh review time
```

### 日志分析
```bash
./scripts/quick_start.sh review log
```

### 导出交易数据
```bash
./scripts/quick_start.sh review export trades.csv
```

---

## 📁 日志文件

### 主日志
```
user_data/logs/freqtrade.log
```
- 级别：DEBUG
- 格式：详细
- 大小：10MB 轮转

### 交易信号日志
```
user_data/logs/trade_signals.log
```
- 级别：INFO
- 格式：简洁
- 大小：5MB 轮转

### 错误日志
```
user_data/logs/error.log
```
- 级别：ERROR
- 格式：详细
- 大小：5MB 轮转

---

## 🔍 日志解读

### 日志格式
```
时间 - 模块 - 级别 - [文件:行号] - 消息
```

### 示例
```
2026-02-20 10:00:00 - freqtrade.strategy - INFO - [SimpleRSIStrategy.py:150] - Entering long signal for BTC/USDT
```

### 交易信号

**入场信号**（绿色）：
- `Entering long signal for BTC/USDT`
- `Buying BTC/USDT`
- `Entry signal detected`

**出场信号**（红色）：
- `Exiting BTC/USDT`
- `Selling BTC/USDT`
- `Exit signal detected`

### 错误类型

**网络错误**：
- `Connection timeout`
- `Network error`
- `API request failed`

**数据错误**：
- `No data found`
- `Invalid data format`
- `Data parsing error`

**交易所错误**：
- `Insufficient balance`
- `Order rejected`
- `Trading disabled`

---

## 💡 使用建议

### 实时监控
```bash
# 终端 1：实时日志
./scripts/quick_start.sh log-analyze live

# 终端 2：交易信号
./scripts/quick_start.sh log-analyze trades
```

### 每日复盘
```bash
# 生成完整报告
./scripts/quick_start.sh review

# 查看今天的日志
./scripts/quick_start.sh log-analyze today

# 查看错误
./scripts/quick_start.sh log-analyze errors
```

### 每周分析
```bash
# 按交易对分析
./scripts/quick_start.sh review pairs

# 按时间分析
./scripts/quick_start.sh review time

# 导出数据
./scripts/quick_start.sh review export weekly_trades.csv
```

---

## 🛠️ 故障排查

### 问题：没有日志文件
```bash
# 检查配置
grep "log_config" user_data/config_dryrun.json

# 确认日志目录存在
ls -la user_data/logs/
```

### 问题：日志级别不够详细
```bash
# 修改配置为 DEBUG
# 编辑 user_data/config_dryrun.json
# 将 "level": "INFO" 改为 "level": "DEBUG"
```

### 问题：日志文件过大
```bash
# 清理旧日志
./scripts/quick_start.sh log-analyze cleanup
```

---

## 📚 更多信息

- 详细指南：`docs/LOGGING_GUIDE.md`
- 完整文档：`docs/QUICK_REFERENCE.md`
- 配置说明：`user_data/config_dryrun.json`

---

祝你交易顺利，复盘愉快！🎉

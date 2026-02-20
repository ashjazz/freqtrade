# Freqtrade 日志系统与复盘指南

## 📋 目录

1. [日志系统概述](#日志系统概述)
2. [日志配置详解](#日志配置详解)
3. [日志文件说明](#日志文件说明)
4. [日志分析工具](#日志分析工具)
5. [复盘分析工具](#复盘分析工具)
6. [常见日志问题](#常见日志问题)

---

## 日志系统概述

Freqtrade 日志系统已经过配置，提供多级别的日志记录，帮助你：

- ✅ **监控运行状态**：实时了解交易机器人运行情况
- ✅ **分析交易信号**：记录所有买入卖出信号
- ✅ **诊断问题**：快速定位错误和异常
- ✅ **交易复盘**：回顾历史交易，优化策略

---

## 日志配置详解

### 配置文件位置

`user_data/config_dryrun.json` 中的 `log_config` 部分

### 日志级别

| 级别 | 说明 | 使用场景 |
|--------|------|----------|
| **DEBUG** | 详细调试信息 | 开发调试、问题诊断 |
| **INFO** | 一般信息 | 正常运行监控 |
| **WARNING** | 警告信息 | 潜在问题提醒 |
| **ERROR** | 错误信息 | 需要立即处理的问题 |

### 日志文件配置

#### 1. 主日志文件 (`freqtrade.log`)

```json
{
    "file": {
        "class": "logging.handlers.RotatingFileHandler",
        "level": "DEBUG",
        "formatter": "detailed",
        "filename": "user_data/logs/freqtrade.log",
        "maxBytes": 10485760,  // 约 10MB
        "backupCount": 5            // 保留 5 个备份
    }
}
```

**用途**：记录所有级别的日志信息
**格式**：详细格式，包含文件名和行号
**轮转**：文件超过 10MB 自动轮转，保留 5 个备份

#### 2. 交易信号日志 (`trade_signals.log`)

```json
{
    "trade_file": {
        "class": "logging.handlers.RotatingFileHandler",
        "level": "INFO",
        "formatter": "trade",
        "filename": "user_data/logs/trade_signals.log",
        "maxBytes": 5242880,  // 约 5MB
        "backupCount": 3
    }
}
```

**用途**：记录所有交易相关的信号
**格式**：简洁格式，便于快速查看

#### 3. 错误日志 (`error.log`)

```json
{
    "error_file": {
        "class": "logging.handlers.RotatingFileHandler",
        "level": "ERROR",
        "formatter": "detailed",
        "filename": "user_data/logs/error.log",
        "maxBytes": 5242880,
        "backupCount": 3
    }
}
```

**用途**：仅记录错误信息
**用途**：快速定位和解决问题

---

## 日志文件说明

### 日志目录结构

```
user_data/logs/
├── freqtrade.log           # 主日志文件
├── freqtrade.log.1        # 日志备份 1
├── freqtrade.log.2        # 日志备份 2
├── trade_signals.log       # 交易信号日志
├── trade_signals.log.1     # 交易信号备份
├── error.log             # 错误日志
└── error.log.1           # 错误日志备份
```

### 日志格式示例

#### 主日志格式

```
2026-02-20 10:00:00 - freqtrade.strategy - INFO - [SimpleRSIStrategy.py:150] - Entering long signal for BTC/USDT
2026-02-20 10:05:00 - freqtrade.worker - DEBUG - [worker.py:89] - Processing BTC/USDT
```

**格式解析**：
- 时间戳：`2026-02-20 10:00:00`
- 模块名：`freqtrade.strategy`
- 级别：`INFO`
- 位置：`[SimpleRSIStrategy.py:150]`
- 消息：`Entering long signal for BTC/USDT`

#### 交易信号日志格式

```
2026-02-20 10:00:00 [TRADE] Entry signal: BTC/USDT at 50000.00
2026-02-20 10:05:00 [TRADE] Exit signal: BTC/USDT at 50250.00
```

---

## 日志分析工具

### 工具 1：日志分析脚本 (`log_analyzer.sh`)

#### 用法

```bash
# 查看日志摘要
./scripts/quick_start.sh log-analyze summary

# 分析交易信号
./scripts/quick_start.sh log-analyze trades

# 查看错误信息
./scripts/quick_start.sh log-analyze errors

# 实时查看日志
./scripts/quick_start.sh log-analyze live

# 分析特定交易对
./scripts/quick_start.sh log-analyze pair BTC/USDT

# 查看今天的日志
./scripts/quick_start.sh log-analyze today

# 搜索日志
./scripts/quick_start.sh log-analyze search "ERROR"

# 查看统计信息
./scripts/quick_start.sh log-analyze stats

# 性能分析
./scripts/quick_start.sh log-analyze performance

# 清理旧日志
./scripts/quick_start.sh log-analyze cleanup

# 导出日志
./scripts/quick_start.sh log-analyze export export.log
```

#### 功能说明

##### 1. 日志摘要 (`summary`)

显示：
- 日志文件信息（大小、行数、最后修改时间）
- 日志级别统计（DEBUG、INFO、WARNING、ERROR 数量）
- 模块统计（各模块的日志数量）
- 最近的错误（最近 3 条）
- 启动信息

##### 2. 交易信号分析 (`trades`)

显示：
- 交易信号总数
- 最近的交易信号（最近 20 条）
- 入场和出场信号（用不同颜色标记）

##### 3. 错误分析 (`errors`)

显示：
- 错误总数
- 最近的错误（最近 20 条）
- 错误类型统计

##### 4. 实时日志 (`live`)

实时查看日志，并按级别着色：
- 绿色：INFO 和入场信号
- 红色：ERROR 和出场信号
- 黄色：WARNING

##### 5. 交易对分析 (`pair`)

分析特定交易对：
- 交易信号
- 价格信息
- 错误信息

##### 6. 统计信息 (`stats`)

显示：
- 日志文件统计
- 交易对活动统计
- 时间分布统计

##### 7. 性能分析 (`performance`)

显示：
- API 请求数
- 处理延迟
- 策略执行次数
- 信号生成统计

### 工具 2：复盘分析脚本 (`review_tool.py`)

#### 用法

```bash
# 生成完整报告
./scripts/quick_start.sh review

# 或直接使用
python3 scripts/review_tool.py full

# 分析交易数据
./scripts/quick_start.sh review trades

# 按交易对分析
./scripts/quick_start.sh review pairs

# 按时间分析
./scripts/quick_start.sh review time

# 分析日志
./scripts/quick_start.sh review log

# 导出交易数据
./scripts/quick_start.sh review export trades.csv

# 查看帮助
./scripts/quick_start.sh review help
```

#### 功能说明

##### 1. 完整报告 (`full`)

包含以下所有分析：
- 交易汇总分析
- 按交易对分析
- 按时间分析
- 日志分析

##### 2. 交易汇总分析

显示：
- 基本统计（总交易数、已平仓、未平仓）
- 盈亏统计（总盈亏、平均盈亏、最大盈利、最大亏损）
- 胜率统计（胜率、盈利次数、亏损次数）
- 退出原因统计

##### 3. 按交易对分析

显示每个交易对的表现：
- 交易次数
- 总盈亏
- 胜率

##### 4. 按时间分析

显示每个小时段的表现：
- 交易次数
- 总盈亏

##### 5. 导出功能

导出交易数据到 CSV 文件，便于进一步分析：

```csv
id,pair,is_open,open_date,close_date,open_rate,close_rate,...
1,BTC/USDT,False,2026-02-20T10:00:00Z,2026-02-20T10:30:00Z,50000.00,50250.00,...
2,ETH/USDT,False,2026-02-20T11:00:00Z,2026-02-20T11:20:00Z,3000.00,3020.00,...
```

---

## 常见日志问题

### 问题 1：日志文件过大

**症状**：日志文件占用过多磁盘空间

**解决方案**：
```bash
# 清理旧日志
./scripts/quick_start.sh log-analyze cleanup
```

### 问题 2：没有生成日志文件

**症状**：`user_data/logs/` 目录为空

**解决方案**：
1. 检查配置文件中的 `log_config` 是否正确
2. 确认交易机器人已启动
3. 检查日志目录权限

### 问题 3：日志记录不够详细

**症状**：缺少必要的调试信息

**解决方案**：
修改 `config_dryrun.json` 中的日志级别：
```json
{
    "loggers": {
        "": {
            "level": "DEBUG"  // 将 INFO 改为 DEBUG
        }
    }
}
```

### 问题 4：日志中出现大量重复错误

**症状**：同一条错误信息重复出现

**解决方案**：
1. 使用日志分析工具查看错误类型：
```bash
./scripts/quick_start.sh log-analyze errors
```

2. 根据错误类型进行针对性修复
3. 常见错误类型：
   - 网络连接问题
   - API 限制
   - 数据获取失败

---

## 最佳实践

### 1. 定期复盘

建议每天或每周进行一次复盘：

```bash
# 生成完整报告
./scripts/quick_start.sh review

# 查看最近日志
./scripts/quick_start.sh log-analyze recent 100
```

### 2. 监控关键指标

重点关注：
- 胜率变化趋势
- 各交易对表现
- 不同时间段的交易效果
- 错误频率

### 3. 日志备份

定期备份重要日志：

```bash
# 导出日志
./scripts/quick_start.sh log-analyze export backup_$(date +%Y%m%d).log
```

### 4. 清理策略

定期清理旧日志文件：

```bash
# 每周清理一次
./scripts/quick_start.sh log-analyze cleanup
```

---

## 日志与复盘工作流

### 每日工作流

1. **启动时**
   ```bash
   # 实时查看日志
   ./scripts/quick_start.sh log-analyze live
   ```

2. **运行中**
   ```bash
   # 查看交易信号
   ./scripts/quick_start.sh log-analyze trades
   ```

3. **结束复盘**
   ```bash
   # 生成完整报告
   ./scripts/quick_start.sh review

   # 查看错误
   ./scripts/quick_start.sh log-analyze errors
   ```

### 每周工作流

1. **数据分析**
   ```bash
   # 按交易对分析
   ./scripts/quick_start.sh review pairs

   # 按时间分析
   ./scripts/quick_start.sh review time
   ```

2. **性能评估**
   ```bash
   # 性能分析
   ./scripts/quick_start.sh log-analyze performance
   ```

3. **数据导出**
   ```bash
   # 导出交易数据
   ./scripts/quick_start.sh review export weekly_trades.csv
   ```

---

## 获取帮助

如果遇到日志相关的问题：

1. 查看配置文件：`user_data/config_dryrun.json`
2. 使用分析工具诊断：`./scripts/quick_start.sh log-analyze stats`
3. 查阅官方文档：https://www.freqtrade.io

---

祝你交易顺利，复盘愉快！🚀

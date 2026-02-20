#!/bin/bash

################################################################################
# Freqtrade 日志分析脚本
#
# 用途：分析 Freqtrade 运行日志，提供交易复盘和问题诊断
# 使用：./scripts/log_analyzer.sh [选项]
################################################################################

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
MAGENTA='\033[0;35m'
NC='\033[0m' # No Color

PROJECT_DIR="/Users/jazzash/Data/Mfashion/freqtrade"
LOG_DIR="$PROJECT_DIR/user_data/logs"
MAIN_LOG="$LOG_DIR/freqtrade.log"
TRADE_LOG="$LOG_DIR/trade_signals.log"
ERROR_LOG="$LOG_DIR/error.log"

# 显示帮助信息
show_help() {
    echo -e "${GREEN}=== Freqtrade 日志分析工具 ===${NC}"
    echo ""
    echo "用法: $0 [选项]"
    echo ""
    echo "选项:"
    echo -e "  ${BLUE}summary${NC}         - 显示日志摘要（默认）"
    echo -e "  ${BLUE}trades${NC}          - 分析交易信号"
    echo -e "  ${BLUE}errors${NC}          - 显示错误信息"
    echo -e "  ${BLUE}live${NC}            - 实时查看日志"
    echo -e "  ${BLUE}pair${NC} <交易对>     - 分析特定交易对"
    echo -e "  ${BLUE}today${NC}           - 显示今天的日志"
    echo -e "  ${BLUE}hour${NC} <小时>      - 显示特定小时的日志"
    echo -e "  ${BLUE}recent${NC} <行数>    - 显示最近的日志（默认 100 行）"
    echo -e "  ${BLUE}search${NC} <关键词>   - 搜索日志"
    echo -e "  ${BLUE}stats${NC}           - 显示统计信息"
    echo -e "  ${BLUE}performance${NC}      - 分析性能指标"
    echo -e "  ${BLUE}cleanup${NC}          - 清理旧日志"
    echo -e "  ${BLUE}export${NC} <文件>    - 导出日志到文件"
    echo -e "  ${BLUE}help${NC}            - 显示此帮助信息"
    echo ""
}

# 显示日志摘要
show_summary() {
    echo -e "${GREEN}=== 日志摘要 ===${NC}"
    echo ""

    # 检查日志文件是否存在
    if [ ! -f "$MAIN_LOG" ]; then
        echo -e "${RED}未找到主日志文件：$MAIN_LOG${NC}"
        echo -e "${YELLOW}请先运行交易机器人${NC}"
        return
    fi

    # 日志文件信息
    LOG_SIZE=$(du -h "$MAIN_LOG" 2>/dev/null | cut -f1)
    LOG_LINES=$(wc -l < "$MAIN_LOG" 2>/dev/null)
    LAST_MODIFIED=$(stat -f "%Sm" -t "%Y-%m-%d %H:%M:%S" "$MAIN_LOG" 2>/dev/null)

    echo -e "${CYAN}📁 日志文件信息${NC}"
    echo -e "  文件大小: ${GREEN}$LOG_SIZE${NC}"
    echo -e "  总行数: ${GREEN}$LOG_LINES${NC}"
    echo -e "  最后修改: ${GREEN}$LAST_MODIFIED${NC}"
    echo ""

    # 日志级别统计
    echo -e "${CYAN}📊 日志级别统计${NC}"
    echo -e "  DEBUG:  ${GREEN}$(grep -c "\- DEBUG \-" "$MAIN_LOG" 2>/dev/null || echo 0)${NC}"
    echo -e "  INFO:   ${GREEN}$(grep -c "\- INFO \-" "$MAIN_LOG" 2>/dev/null || echo 0)${NC}"
    echo -e "  WARNING: ${YELLOW}$(grep -c "\- WARNING \-" "$MAIN_LOG" 2>/dev/null || echo 0)${NC}"
    echo -e "  ERROR:  ${RED}$(grep -c "\- ERROR \-" "$MAIN_LOG" 2>/dev/null || echo 0)${NC}"
    echo ""

    # 模块统计
    echo -e "${CYAN}📦 模块统计${NC}"
    echo -e "  freqtrade.rpc:      ${GREEN}$(grep -c "freqtrade.rpc" "$MAIN_LOG" 2>/dev/null || echo 0)${NC}"
    echo -e "  freqtrade.worker:   ${GREEN}$(grep -c "freqtrade.worker" "$MAIN_LOG" 2>/dev/null || echo 0)${NC}"
    echo -e "  freqtrade.strategy: ${GREEN}$(grep -c "freqtrade.strategy" "$MAIN_LOG" 2>/dev/null || echo 0)${NC}"
    echo ""

    # 最近的错误
    RECENT_ERRORS=$(grep "\- ERROR \-" "$MAIN_LOG" 2>/dev/null | tail -3)
    if [ -n "$RECENT_ERRORS" ]; then
        echo -e "${CYAN}⚠️  最近的错误（3 条）${NC}"
        echo "$RECENT_ERRORS" | while IFS= read -r line; do
            echo -e "  ${RED}$line${NC}"
        done
        echo ""
    else
        echo -e "${CYAN}⚠️  最近的错误${NC}"
        echo -e "  ${GREEN}无错误${NC}"
        echo ""
    fi

    # 启动信息
    START_INFO=$(grep -i "Starting" "$MAIN_LOG" 2>/dev/null | head -1)
    if [ -n "$START_INFO" ]; then
        echo -e "${CYAN}🚀 启动信息${NC}"
        echo -e "  ${GREEN}$START_INFO${NC}"
        echo ""
    fi
}

# 分析交易信号
analyze_trades() {
    echo -e "${GREEN}=== 交易信号分析 ===${NC}"
    echo ""

    if [ -f "$TRADE_LOG" ]; then
        echo -e "${CYAN}📊 交易信号统计${NC}"
        TOTAL_SIGNALS=$(wc -l < "$TRADE_LOG" 2>/dev/null)
        echo -e "  总信号数: ${GREEN}$TOTAL_SIGNALS${NC}"
        echo ""

        echo -e "${CYAN}📈 最近的交易信号${NC}"
        tail -20 "$TRADE_LOG" | while IFS= read -r line; do
            echo "  $line"
        done
    else
        echo -e "${YELLOW}未找到交易日志文件：$TRADE_LOG${NC}"
        echo ""
        echo -e "${CYAN}从主日志分析交易信号...${NC}"

        # 从主日志中提取交易相关日志
        grep -i "entry\|exit\|buy\|sell\|trade" "$MAIN_LOG" 2>/dev/null | tail -20 | while IFS= read -r line; do
            if echo "$line" | grep -qi "entry.*signal\|buy.*signal"; then
                echo -e "  ${GREEN}$line${NC}"
            elif echo "$line" | grep -qi "exit.*signal\|sell.*signal"; then
                echo -e "  ${RED}$line${NC}"
            else
                echo "  $line"
            fi
        done
    fi
}

# 显示错误信息
show_errors() {
    echo -e "${GREEN}=== 错误信息分析 ===${NC}"
    echo ""

    if [ -f "$ERROR_LOG" ]; then
        ERROR_COUNT=$(wc -l < "$ERROR_LOG" 2>/dev/null)
        echo -e "${CYAN}📊 错误统计${NC}"
        echo -e "  总错误数: ${RED}$ERROR_COUNT${NC}"
        echo ""

        echo -e "${CYAN}❌ 最近的错误${NC}"
        tail -20 "$ERROR_LOG" | while IFS= read -r line; do
            echo -e "  ${RED}$line${NC}"
        done
    else
        echo -e "${YELLOW}未找到错误日志文件：$ERROR_LOG${NC}"
        echo ""
        echo -e "${CYAN}从主日志分析错误...${NC}"

        ERROR_COUNT=$(grep -c "\- ERROR \-" "$MAIN_LOG" 2>/dev/null || echo 0)
        echo -e "  总错误数: ${RED}$ERROR_COUNT${NC}"
        echo ""

        if [ "$ERROR_COUNT" -gt 0 ]; then
            echo -e "${CYAN}❌ 最近的错误${NC}"
            grep "\- ERROR \-" "$MAIN_LOG" 2>/dev/null | tail -20 | while IFS= read -r line; do
                echo -e "  ${RED}$line${NC}"
            done
        else
            echo -e "${GREEN}无错误${NC}"
        fi
    fi
}

# 实时查看日志
live_log() {
    echo -e "${GREEN}=== 实时日志（按 Ctrl+C 退出）===${NC}"
    echo ""

    if [ -f "$MAIN_LOG" ]; then
        tail -f "$MAIN_LOG" | while IFS= read -r line; do
            if echo "$line" | grep -q "\- ERROR \-"; then
                echo -e "${RED}$line${NC}"
            elif echo "$line" | grep -q "\- WARNING \-"; then
                echo -e "${YELLOW}$line${NC}"
            elif echo "$line" | grep -qi "entry\|buy"; then
                echo -e "${GREEN}$line${NC}"
            elif echo "$line" | grep -qi "exit\|sell"; then
                echo -e "${MAGENTA}$line${NC}"
            else
                echo "$line"
            fi
        done
    else
        echo -e "${RED}未找到日志文件：$MAIN_LOG${NC}"
    fi
}

# 分析特定交易对
analyze_pair() {
    if [ -z "$1" ]; then
        echo -e "${RED}错误：请指定交易对${NC}"
        echo -e "${YELLOW}用法：$0 pair BTC/USDT${NC}"
        return
    fi

    echo -e "${GREEN}=== 交易对分析：$1 ===${NC}"
    echo ""

    PAIR="$1"
    # 将 / 替换为 _
    PAIR_ESCAPED="${PAIR//\//_}"

    echo -e "${CYAN}📊 交易信号${NC}"
    grep -i "$PAIR_ESCAPED" "$MAIN_LOG" 2>/dev/null | grep -i "entry\|exit\|buy\|sell" | tail -20 | while IFS= read -r line; do
        if echo "$line" | grep -qi "entry\|buy"; then
            echo -e "  ${GREEN}$line${NC}"
        elif echo "$line" | grep -qi "exit\|sell"; then
            echo -e "  ${RED}$line${NC}"
        else
            echo "  $line"
        fi
    done

    echo ""
    echo -e "${CYAN}📈 价格信息${NC}"
    grep "$PAIR_ESCAPED" "$MAIN_LOG" 2>/dev/null | grep -i "price\|rate" | tail -10 | while IFS= read -r line; do
        echo "  $line"
    done

    echo ""
    echo -e "${CYAN}⚠️  错误信息${NC}"
    grep "$PAIR_ESCAPED" "$MAIN_LOG" 2>/dev/null | grep "\- ERROR \-" | tail -5 | while IFS= read -r line; do
        echo -e "  ${RED}$line${NC}"
    done
}

# 显示今天的日志
show_today() {
    TODAY=$(date "+%Y-%m-%d")
    echo -e "${GREEN}=== 今天的日志（$TODAY）===${NC}"
    echo ""

    grep "^$TODAY" "$MAIN_LOG" 2>/dev/null | tail -50
}

# 显示特定小时的日志
show_hour() {
    if [ -z "$1" ]; then
        HOUR=$(date "+%Y-%m-%d %H")
    else
        HOUR=$(date "+%Y-%m-%d")" $1"
    fi

    echo -e "${GREEN}=== 时间段的日志（$HOUR:xx）===${NC}"
    echo ""

    grep "$HOUR:" "$MAIN_LOG" 2>/dev/null
}

# 显示最近的日志
show_recent() {
    LINES=${1:-100}
    echo -e "${GREEN}=== 最近的日志（$LINES 行）===${NC}"
    echo ""

    tail -n "$LINES" "$MAIN_LOG" 2>/dev/null
}

# 搜索日志
search_log() {
    if [ -z "$1" ]; then
        echo -e "${RED}错误：请指定搜索关键词${NC}"
        echo -e "${YELLOW}用法：$0 search 关键词${NC}"
        return
    fi

    echo -e "${GREEN}=== 搜索结果：$1 ===${NC}"
    echo ""

    grep -i "$1" "$MAIN_LOG" 2>/dev/null | tail -50
}

# 显示统计信息
show_stats() {
    echo -e "${GREEN}=== 统计信息 ===${NC}"
    echo ""

    # 日志文件统计
    if [ -f "$MAIN_LOG" ]; then
        echo -e "${CYAN}📁 主日志${NC}"
        LOG_SIZE=$(du -h "$MAIN_LOG" 2>/dev/null | cut -f1)
        LOG_LINES=$(wc -l < "$MAIN_LOG" 2>/dev/null)
        echo "  文件：$MAIN_LOG"
        echo "  大小：$LOG_SIZE"
        echo "  行数：$LOG_LINES"
        echo ""
    fi

    # 交易对统计
    echo -e "${CYAN}💱 交易对活动${NC}"
    grep -oE "BTC/USDT|ETH/USDT|BNB/USDT|SOL/USDT|DOGE/USDT" "$MAIN_LOG" 2>/dev/null | sort | uniq -c | sort -rn | while read count pair; do
        echo -e "  $pair: ${GREEN}$count${NC}"
    done
    echo ""

    # 时间统计
    echo -e "${CYAN}⏰ 时间分布${NC}"
    grep -oE "[0-9]{2}:[0-9]{2}:[0-9]{2}" "$MAIN_LOG" 2>/dev/null | cut -d: -f1 | sort | uniq -c | sort -rn | while read count hour; do
        echo -e "  $hour:xx: ${GREEN}$count${NC}"
    done
}

# 性能分析
analyze_performance() {
    echo -e "${GREEN}=== 性能分析 ===${NC}"
    echo ""

    # API 请求统计
    echo -e "${CYAN}🌐 API 请求统计${NC}"
    API_REQUESTS=$(grep -c "api_request\|Request" "$MAIN_LOG" 2>/dev/null || echo 0)
    echo -e "  API 请求数：${GREEN}$API_REQUESTS${NC}"
    echo ""

    # 处理延迟统计
    echo -e "${CYAN}⚡ 处理延迟${NC}"
    grep -i "delay\|timeout\|latency" "$MAIN_LOG" 2>/dev/null | tail -10 | while IFS= read -r line; do
        echo "  $line"
    done
    echo ""

    # 策略执行统计
    echo -e "${CYAN}📊 策略执行${NC}"
    STRATEGY_RUNS=$(grep -c "populate.*trend\|analyzing.*market" "$MAIN_LOG" 2>/dev/null || echo 0)
    echo -e "  策略执行次数：${GREEN}$STRATEGY_RUNS${NC}"
    echo ""

    # 信号生成统计
    ENTRY_SIGNALS=$(grep -c "entry.*signal\|buy.*signal" "$MAIN_LOG" 2>/dev/null || echo 0)
    EXIT_SIGNALS=$(grep -c "exit.*signal\|sell.*signal" "$MAIN_LOG" 2>/dev/null || echo 0)
    echo -e "  入场信号：${GREEN}$ENTRY_SIGNALS${NC}"
    echo -e "  出场信号：${GREEN}$EXIT_SIGNALS${NC}"
}

# 清理旧日志
cleanup_logs() {
    echo -e "${GREEN}=== 清理旧日志 ===${NC}"
    echo ""

    # 备份当前日志
    TIMESTAMP=$(date "+%Y%m%d_%H%M%S")
    BACKUP_DIR="$LOG_DIR/backup_$TIMESTAMP"

    echo -e "${CYAN}📦 备份当前日志${NC}"
    mkdir -p "$BACKUP_DIR"
    cp -r "$LOG_DIR"/*.log "$BACKUP_DIR/" 2>/dev/null
    echo -e "  ${GREEN}备份完成：$BACKUP_DIR${NC}"
    echo ""

    # 清理超过 7 天的备份
    echo -e "${CYAN}🗑️  清理旧备份${NC}"
    find "$LOG_DIR" -name "backup_*" -type d -mtime +7 -exec rm -rf {} \; 2>/dev/null
    echo -e "  ${GREEN}清理完成${NC}"
    echo ""

    # 清理日志文件（保留最近 1000 行）
    echo -e "${CYAN}🔄 清理主日志${NC}"
    if [ -f "$MAIN_LOG" ]; then
        TOTAL_LINES=$(wc -l < "$MAIN_LOG" 2>/dev/null)
        if [ "$TOTAL_LINES" -gt 1000 ]; then
            tail -n 1000 "$MAIN_LOG" > "$MAIN_LOG.tmp"
            mv "$MAIN_LOG.tmp" "$MAIN_LOG"
            echo -e "  ${GREEN}清理完成，保留最近 1000 行${NC}"
        else
            echo -e "  ${GREEN}无需清理${NC}"
        fi
    fi
}

# 导出日志
export_logs() {
    if [ -z "$1" ]; then
        EXPORT_FILE="$LOG_DIR/export_$(date "+%Y%m%d_%H%M%S").log"
    else
        EXPORT_FILE="$1"
    fi

    echo -e "${GREEN}=== 导出日志到：$EXPORT_FILE ===${NC}"
    echo ""

    if [ -f "$MAIN_LOG" ]; then
        cp "$MAIN_LOG" "$EXPORT_FILE"
        EXPORT_SIZE=$(du -h "$EXPORT_FILE" 2>/dev/null | cut -f1)
        echo -e "${GREEN}导出完成，文件大小：$EXPORT_SIZE${NC}"
    else
        echo -e "${RED}未找到日志文件：$MAIN_LOG${NC}"
    fi
}

# 主程序
main() {
    cd "$PROJECT_DIR"

    case "$1" in
        summary|"")
            show_summary
            ;;
        trades)
            analyze_trades
            ;;
        errors)
            show_errors
            ;;
        live)
            live_log
            ;;
        pair)
            analyze_pair "$2"
            ;;
        today)
            show_today
            ;;
        hour)
            show_hour "$2"
            ;;
        recent)
            show_recent "$2"
            ;;
        search)
            search_log "$2"
            ;;
        stats)
            show_stats
            ;;
        performance)
            analyze_performance
            ;;
        cleanup)
            cleanup_logs
            ;;
        export)
            export_logs "$2"
            ;;
        help|--help|-h)
            show_help
            ;;
        *)
            echo -e "${RED}错误：未知选项 '$1'${NC}"
            echo ""
            show_help
            exit 1
            ;;
    esac
}

# 执行主程序
main "$@"

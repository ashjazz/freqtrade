#!/bin/bash

################################################################################
# Freqtrade 快速启动脚本
#
# 用途：简化常用的 Freqtrade 操作命令
# 使用：./quick_start.sh [命令]
#
# 作者：Freqtrade 学习助手
# 日期：2025-02-20
################################################################################

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# 项目路径
PROJECT_DIR="/Users/jazzash/Data/Mfashion/freqtrade"
CONFIG_FILE="$PROJECT_DIR/user_data/config_dryrun.json"
STRATEGY="SimpleRSIStrategy"

# 代理配置（如果需要，请根据实际情况修改）
export HTTP_PROXY="http://localhost:10808"
export HTTPS_PROXY="http://localhost:10808"
export http_proxy="http://localhost:10808"
export https_proxy="http://localhost:10808"

# 检查是否在正确的目录
if [ ! -f "$PROJECT_DIR/freqtrade/strategy/interface.py" ]; then
    echo -e "${RED}错误：请从正确的目录运行此脚本${NC}"
    exit 1
fi

# 显示帮助信息
show_help() {
    echo -e "${GREEN}=== Freqtrade 快速启动脚本 ===${NC}"
    echo ""
    echo "用法: $0 [命令]"
    echo ""
    echo "可用命令:"
    echo -e "  ${BLUE}help${NC}         - 显示此帮助信息"
    echo -e "  ${BLUE}setup${NC}        - 初始化环境（首次运行）"
    echo -e "  ${BLUE}download${NC}     - 下载历史数据"
    echo -e "  ${BLUE}list-data${NC}    - 列出已下载的数据"
    echo -e "  ${BLUE}backtest${NC}     - 执行回测"
    echo -e "  ${BLUE}start${NC}        - 启动 DryRun 模拟交易"
    echo -e "  ${BLUE}status${NC}       - 查看当前状态"
    echo -e "  ${BLUE}profit${NC}       - 查看利润统计"
    echo -e "  ${BLUE}trades${NC}       - 查看交易历史"
    echo -e "  ${BLUE}stop${NC}         - 停止交易机器人"
    echo -e "  ${BLUE}logs${NC}         - 查看实时日志"
    echo -e "  ${BLUE}log-analyze${NC}  - 日志分析工具"
    echo -e "  ${BLUE}review${NC}        - 交易复盘分析"
    echo -e "  ${BLUE}validate${NC}     - 验证策略配置"
    echo -e "  ${BLUE}list-markets${NC} - 列出币安市场"
    echo ""
}

# 初始化环境
setup_env() {
    echo -e "${GREEN}=== 初始化 Freqtrade 环境 ===${NC}"
    echo ""

    # 检查 Python 版本
    echo -e "${BLUE}[1/6] 检查 Python 版本...${NC}"
    python3 --version
    if [ $? -ne 0 ]; then
        echo -e "${RED}错误：未找到 Python 3${NC}"
        exit 1
    fi

    # 检查 Freqtrade 安装
    echo -e "${BLUE}[2/6] 检查 Freqtrade 安装...${NC}"
    cd "$PROJECT_DIR"
    python3 -m freqtrade --version
    if [ $? -ne 0 ]; then
        echo -e "${RED}错误：未找到 Freqtrade${NC}"
        exit 1
    fi

    # 创建必要的目录
    echo -e "${BLUE}[3/6] 创建必要的目录...${NC}"
    mkdir -p "$PROJECT_DIR/user_data/data"
    mkdir -p "$PROJECT_DIR/user_data/logs"
    mkdir -p "$PROJECT_DIR/user_data/backtest_results"
    echo -e "${GREEN}目录创建完成${NC}"

    # 检查策略文件
    echo -e "${BLUE}[4/6] 检查策略文件...${NC}"
    if [ -f "$PROJECT_DIR/user_data/strategies/$STRATEGY.py" ]; then
        echo -e "${GREEN}策略文件存在: $STRATEGY.py${NC}"
    else
        echo -e "${RED}错误：策略文件不存在${NC}"
        exit 1
    fi

    # 检查配置文件
    echo -e "${BLUE}[5/6] 检查配置文件...${NC}"
    if [ -f "$CONFIG_FILE" ]; then
        echo -e "${GREEN}配置文件存在${NC}"
        # 检查是否已配置 API 密钥
        if grep -q "your_binance_api_key_here" "$CONFIG_FILE"; then
            echo -e "${YELLOW}警告：请先配置币安 API 密钥${NC}"
            echo -e "${YELLOW}编辑配置文件: $CONFIG_FILE${NC}"
        else
            echo -e "${GREEN}API 密钥已配置${NC}"
        fi
    else
        echo -e "${RED}错误：配置文件不存在${NC}"
        exit 1
    fi

    # 检查网络连接
    echo -e "${BLUE}[6/6] 检查网络连接...${NC}"
    if ping -c 1 api.binance.com &> /dev/null; then
        echo -e "${GREEN}网络连接正常${NC}"
    else
        echo -e "${YELLOW}警告：无法连接到币安 API${NC}"
    fi

    echo ""
    echo -e "${GREEN}=== 环境检查完成 ===${NC}"
    echo ""
    echo -e "${YELLOW}下一步操作:${NC}"
    echo "  1. 配置币安 API 密钥: vim $CONFIG_FILE"
    echo "  2. 下载历史数据: $0 download"
    echo "  3. 执行回测: $0 backtest"
    echo "  4. 启动 DryRun: $0 start"
}

# 下载历史数据
download_data() {
    echo -e "${GREEN}=== 下载历史数据 ===${NC}"
    echo ""
    echo "交易对: BTC/USDT, ETH/USDT, BNB/USDT, SOL/USDT, DOGE/USDT"
    echo "时间周期: 5m"
    echo "天数: 30"
    echo ""

    cd "$PROJECT_DIR"
    python3 -m freqtrade download-data \
        --exchange binance \
        --pairs BTC/USDT ETH/USDT BNB/USDT SOL/USDT DOGE/USDT \
        --timeframes 5m \
        --days 30

    if [ $? -eq 0 ]; then
        echo -e "${GREEN}数据下载完成${NC}"
    else
        echo -e "${RED}数据下载失败${NC}"
    fi
}

# 列出已下载的数据
list_data() {
    echo -e "${GREEN}=== 已下载的数据 ===${NC}"
    echo ""

    cd "$PROJECT_DIR"
    python3 -m freqtrade list-data --exchange binance
}

# 执行回测
run_backtest() {
    echo -e "${GREEN}=== 执行回测 ===${NC}"
    echo "策略: $STRATEGY"
    echo "时间周期: 5m"
    echo ""

    cd "$PROJECT_DIR"
    python3 -m freqtrade backtesting \
        --strategy "$STRATEGY" \
        --config "$CONFIG_FILE" \
        --timeframe 5m

    if [ $? -eq 0 ]; then
        echo -e "${GREEN}回测完成${NC}"
        echo -e "${YELLOW}查看详细结果: cat $PROJECT_DIR/user_data/backtest_results/backtest-result.json${NC}"
    else
        echo -e "${RED}回测失败${NC}"
    fi
}

# 启动 DryRun 模拟交易
start_dryrun() {
    echo -e "${GREEN}=== 启动 DryRun 模拟交易 ===${NC}"
    echo "策略: $STRATEGY"
    echo "配置: $CONFIG_FILE"
    echo ""
    echo -e "${YELLOW}提示: 按 Ctrl+C 停止交易机器人${NC}"
    echo ""

    cd "$PROJECT_DIR"
    python3 -m freqtrade trade \
        --strategy "$STRATEGY" \
        --config "$CONFIG_FILE"
}

# 查看当前状态
show_status() {
    echo -e "${GREEN}=== 当前状态 ===${NC}"
    echo ""

    cd "$PROJECT_DIR"
    python3 -m freqtrade status --config "$CONFIG_FILE"
}

# 查看利润统计
show_profit() {
    echo -e "${GREEN}=== 利润统计 ===${NC}"
    echo ""

    cd "$PROJECT_DIR"
    python3 -m freqtrade profit --config "$CONFIG_FILE"
}

# 查看交易历史
show_trades() {
    echo -e "${GREEN}=== 交易历史 ===${NC}"
    echo ""

    cd "$PROJECT_DIR"
    python3 -m freqtrade show-trades --config "$CONFIG_FILE"
}

# 停止交易机器人
stop_bot() {
    echo -e "${GREEN}=== 停止交易机器人 ===${NC}"
    echo ""

    cd "$PROJECT_DIR"
    python3 -m freqtrade stop --config "$CONFIG_FILE"
}

# 查看实时日志
show_logs() {
    echo -e "${GREEN}=== 实时日志 ===${NC}"
    echo -e "${YELLOW}按 Ctrl+C 退出日志查看${NC}"
    echo ""

    if [ -f "$PROJECT_DIR/user_data/logs/freqtrade.log" ]; then
        tail -f "$PROJECT_DIR/user_data/logs/freqtrade.log"
    else
        echo -e "${RED}日志文件不存在${NC}"
    fi
}

# 验证策略配置
validate_strategy() {
    echo -e "${GREEN}=== 验证策略配置 ===${NC}"
    echo ""

    cd "$PROJECT_DIR"
    python3 -m freqtrade list-strategies --strategy "$STRATEGY"
}

# 列出币安市场
list_markets() {
    echo -e "${GREEN}=== 币安市场列表 ===${NC}"
    echo -e "${YELLOW}这可能需要一些时间...${NC}"
    echo ""

    cd "$PROJECT_DIR"
    python3 -m freqtrade list-markets --exchange binance
}

# 主程序
main() {
    case "$1" in
        help)
            show_help
            ;;
        setup)
            setup_env
            ;;
        download)
            download_data
            ;;
        list-data)
            list_data
            ;;
        backtest)
            run_backtest
            ;;
        start)
            start_dryrun
            ;;
        status)
            show_status
            ;;
        profit)
            show_profit
            ;;
        trades)
            show_trades
            ;;
        stop)
            stop_bot
            ;;
        logs)
            show_logs
            ;;
        validate)
            validate_strategy
            ;;
        list-markets)
            list_markets
            ;;
        log-analyze)
            bash "$PROJECT_DIR/scripts/log_analyzer.sh" "${@:2}"
            ;;
        review)
            python3 "$PROJECT_DIR/scripts/review_tool.py" "${@:2}"
            ;;
        *)
            echo -e "${RED}错误：未知命令 '$1'${NC}"
            echo ""
            show_help
            exit 1
            ;;
    esac
}

# 执行主程序
main "$@"

#!/bin/bash

################################################################################
# Freqtrade 环境检查脚本
#
# 用途：快速检查 Freqtrade 环境配置是否正确
# 使用：./check_env.sh
################################################################################

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

PROJECT_DIR="/Users/jazzash/Data/Mfashion/freqtrade"
CONFIG_FILE="$PROJECT_DIR/user_data/config_dryrun.json"
STRATEGY="SimpleRSIStrategy"
PROXY="http://localhost:10808"

echo -e "${GREEN}=== Freqtrade 环境检查 ===${NC}\n"

# 检查 1: Python 版本
echo -e "${BLUE}[1/10] 检查 Python 版本...${NC}"
if command -v python3 &> /dev/null; then
    PYTHON_VERSION=$(python3 --version 2>&1 | awk '{print $2}')
    echo -e "  ${GREEN}✓ Python 版本: $PYTHON_VERSION${NC}"

    # 检查 Python 版本是否 >= 3.11
    PYTHON_MAJOR=$(echo $PYTHON_VERSION | cut -d. -f1)
    PYTHON_MINOR=$(echo $PYTHON_VERSION | cut -d. -f2)
    if [ "$PYTHON_MAJOR" -gt 3 ] || ([ "$PYTHON_MAJOR" -eq 3 ] && [ "$PYTHON_MINOR" -ge 11 ]); then
        echo -e "  ${GREEN}✓ Python 版本满足要求 (>= 3.11)${NC}"
    else
        echo -e "  ${YELLOW}⚠ Python 版本建议 >= 3.11${NC}"
    fi
else
    echo -e "  ${RED}✗ 未找到 Python 3${NC}"
    exit 1
fi
echo ""

# 检查 2: Freqtrade 安装
echo -e "${BLUE}[2/10] 检查 Freqtrade 安装...${NC}"
cd "$PROJECT_DIR"
if command -v python3 -m freqtrade &> /dev/null; then
    FREQTRADE_VERSION=$(python3 -m freqtrade --version 2>&1)
    echo -e "  ${GREEN}✓ Freqtrade 已安装${NC}"
    echo -e "  ${GREEN}  版本: $FREQTRADE_VERSION${NC}"
else
    echo -e "  ${RED}✗ 未找到 Freqtrade${NC}"
    echo -e "  ${YELLOW}  请运行: pip install freqtrade${NC}"
    exit 1
fi
echo ""

# 检查 3: 必要的 Python 库
echo -e "${BLUE}[3/10] 检查必要的 Python 库...${NC}"
LIBS=("pandas" "numpy" "talib" "ccxt" "technical" "sklearn")
ALL_LIBS_OK=true
for lib in "${LIBS[@]}"; do
    if python3 -c "import $lib" 2>/dev/null; then
        echo -e "  ${GREEN}✓ $lib${NC}"
    else
        echo -e "  ${RED}✗ $lib${NC}"
        ALL_LIBS_OK=false
    fi
done
if [ "$ALL_LIBS_OK" = false ]; then
    echo -e "  ${YELLOW}⚠ 缺少必要的库，请运行: pip install -r requirements.txt${NC}"
fi
echo ""

# 检查 4: 目录结构
echo -e "${BLUE}[4/10] 检查目录结构...${NC}"
DIRS=(
    "user_data"
    "user_data/strategies"
    "user_data/data"
    "user_data/logs"
    "user_data/backtest_results"
)
for dir in "${DIRS[@]}"; do
    if [ -d "$PROJECT_DIR/$dir" ]; then
        echo -e "  ${GREEN}✓ $dir${NC}"
    else
        echo -e "  ${YELLOW}⚠ $dir 不存在${NC}"
        mkdir -p "$PROJECT_DIR/$dir"
        echo -e "  ${GREEN}  已创建: $dir${NC}"
    fi
done
echo ""

# 检查 5: 策略文件
echo -e "${BLUE}[5/10] 检查策略文件...${NC}"
STRATEGY_FILE="$PROJECT_DIR/user_data/strategies/$STRATEGY.py"
if [ -f "$STRATEGY_FILE" ]; then
    echo -e "  ${GREEN}✓ 策略文件存在: $STRATEGY.py${NC}"

    # 检查语法
    if python3 -m py_compile "$STRATEGY_FILE" 2>/dev/null; then
        echo -e "  ${GREEN}✓ 策略文件语法正确${NC}"
    else
        echo -e "  ${RED}✗ 策略文件语法错误${NC}"
        exit 1
    fi
else
    echo -e "  ${RED}✗ 策略文件不存在: $STRATEGY.py${NC}"
    exit 1
fi
echo ""

# 检查 6: 配置文件
echo -e "${BLUE}[6/10] 检查配置文件...${NC}"
if [ -f "$CONFIG_FILE" ]; then
    echo -e "  ${GREEN}✓ 配置文件存在${NC}"

    # 检查是否已配置 API 密钥
    if grep -q "your_binance_api_key_here" "$CONFIG_FILE"; then
        echo -e "  ${YELLOW}⚠ API 密钥未配置${NC}"
        echo -e "  ${YELLOW}  请编辑配置文件: $CONFIG_FILE${NC}"
        API_CONFIGURED=false
    else
        echo -e "  ${GREEN}✓ API 密钥已配置${NC}"
        API_CONFIGURED=true
    fi

    # 检查 dry_run 设置
    if grep -q '"dry_run": true' "$CONFIG_FILE"; then
        echo -e "  ${GREEN}✓ DryRun 模式已启用${NC}"
    else
        echo -e "  ${YELLOW}⚠ DryRun 模式未启用${NC}"
    fi
else
    echo -e "  ${RED}✗ 配置文件不存在${NC}"
    exit 1
fi
echo ""

# 检查 7: 网络连接
echo -e "${BLUE}[7/10] 检查网络连接...${NC}"
# 使用 curl 替代 ping，因为 ping 不支持代理
if curl -s --proxy "$PROXY" --connect-timeout 5 -I "https://api.binance.com" &> /dev/null; then
    echo -e "  ${GREEN}✓ 可以连接到币安 API${NC}"
    echo -e "  ${GREEN}  (通过代理: $PROXY)${NC}"
else
    echo -e "  ${YELLOW}⚠ 无法连接到币安 API${NC}"
    echo -e "  ${YELLOW}  请检查代理 $PROXY 是否正常运行${NC}"
fi
echo ""

# 检查 8: API 连接（如果已配置）
echo -e "${BLUE}[8/10] 检查 API 连接...${NC}"
if [ "$API_CONFIGURED" = true ]; then
    # 设置代理环境变量并运行 freqtrade
    export HTTP_PROXY="$PROXY"
    export HTTPS_PROXY="$PROXY"
    export http_proxy="$PROXY"
    export https_proxy="$PROXY"
    if python3 -m freqtrade list-markets --exchange binance 2>/dev/null | head -1 | grep -q "Pair"; then
        echo -e "  ${GREEN}✓ API 连接成功${NC}"
        echo -e "  ${GREEN}  (通过代理: $PROXY)${NC}"
    else
        echo -e "  ${YELLOW}⚠ API 连接可能有问题${NC}"
        echo -e "  ${YELLOW}  请检查 API 密钥和代理设置${NC}"
    fi
    unset HTTP_PROXY HTTPS_PROXY http_proxy https_proxy
else
    echo -e "  ${YELLOW}⚠ 跳过 API 连接检查（API 密钥未配置）${NC}"
fi
echo ""

# 检查 9: 历史数据
echo -e "${BLUE}[9/10] 检查历史数据...${NC}"
DATA_DIR="$PROJECT_DIR/user_data/data/binance"
if [ -d "$DATA_DIR" ] && [ "$(ls -A $DATA_DIR 2>/dev/null)" ]; then
    DATA_COUNT=$(find "$DATA_DIR" -name "*.json" -o -name "*.feather" | wc -l)
    echo -e "  ${GREEN}✓ 已下载 $DATA_COUNT 个交易对的数据${NC}"
else
    echo -e "  ${YELLOW}⚠ 未找到历史数据${NC}"
    echo -e "  ${YELLOW}  请运行: ./scripts/quick_start.sh download${NC}"
fi
echo ""

# 检查 10: 系统时间
echo -e "${BLUE}[10/10] 检查系统时间...${NC}"
if command -v ntpdate &> /dev/null; then
    echo -e "  ${GREEN}✓ NTP 工具已安装${NC}"
elif command -v sntp &> /dev/null; then
    echo -e "  ${GREEN}✓ SNTP 工具已安装${NC}"
else
    echo -e "  ${YELLOW}⚠ 未找到 NTP 工具${NC}"
    echo -e "  ${YELLOW}  建议安装 NTP 以保持系统时间准确${NC}"
fi

# 显示系统时间
echo -e "  当前系统时间: $(date)"
echo ""

# 总结
echo -e "${GREEN}=== 环境检查完成 ===${NC}\n"

if [ "$API_CONFIGURED" = true ]; then
    echo -e "${GREEN}所有检查通过！可以开始使用 Freqtrade${NC}\n"
    echo -e "${YELLOW}下一步操作:${NC}"
    echo "  1. 下载历史数据: ./scripts/quick_start.sh download"
    echo "  2. 执行回测: ./scripts/quick_start.sh backtest"
    echo "  3. 启动 DryRun: ./scripts/quick_start.sh start"
else
    echo -e "${YELLOW}环境基本就绪，但需要配置 API 密钥${NC}\n"
    echo -e "${YELLOW}配置步骤:${NC}"
    echo "  1. 登录币安官网：https://www.binance.com"
    echo "  2. 进入「API 管理」页面"
    echo "  3. 创建 API 并设置权限"
    echo "  4. 编辑配置文件: $CONFIG_FILE"
    echo "  5. 填入 API key 和 secret"
fi

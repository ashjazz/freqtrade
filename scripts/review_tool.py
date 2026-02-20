#!/usr/bin/env python3
"""
Freqtrade 复盘分析工具

用途：分析交易日志和数据库，提供详细的交易复盘报告
使用：python3 scripts/review_tool.py [选项]
"""

import os
import sys
import json
import sqlite3
from datetime import datetime, timedelta
from typing import List, Dict, Any
import re
from pathlib import Path

# 颜色输出类
class Colors:
    GREEN = '\033[0;32m'
    RED = '\033[0;31m'
    YELLOW = '\033[1;33m'
    BLUE = '\033[0;34m'
    CYAN = '\033[0;36m'
    MAGENTA = '\033[0;35m'
    NC = '\033[0m'  # No Color

    @staticmethod
    def print_green(text):
        print(f"{Colors.GREEN}{text}{Colors.NC}")

    @staticmethod
    def print_red(text):
        print(f"{Colors.RED}{text}{Colors.NC}")

    @staticmethod
    def print_yellow(text):
        print(f"{Colors.YELLOW}{text}{Colors.NC}")

    @staticmethod
    def print_blue(text):
        print(f"{Colors.BLUE}{text}{Colors.NC}")

    @staticmethod
    def print_cyan(text):
        print(f"{Colors.CYAN}{text}{Colors.NC}")


# Freqtrade 复盘分析器
class FreqtradeReviewer:
    def __init__(self, project_dir: str):
        self.project_dir = Path(project_dir)
        self.log_dir = self.project_dir / "user_data" / "logs"
        self.db_dir = self.project_dir / "user_data"
        self.main_log = self.log_dir / "freqtrade.log"
        self.trade_log = self.log_dir / "trade_signals.log"

    def print_header(self, title: str):
        """打印标题"""
        print(f"\n{Colors.GREEN}{'=' * 60}{Colors.NC}")
        print(f"{Colors.GREEN}  {title}{Colors.NC}")
        print(f"{Colors.GREEN}{'=' * 60}{Colors.NC}\n")

    def analyze_trades_from_db(self) -> List[Dict[str, Any]]:
        """从数据库读取交易数据"""
        trades = []

        # 查找数据库文件
        db_files = list(self.db_dir.glob("*.db")) + list(self.db_dir.glob("**/*.db"))

        if not db_files:
            Colors.print_red("未找到数据库文件")
            return trades

        # 使用第一个找到的数据库
        db_file = db_files[0]
        Colors.print_cyan(f"使用数据库：{db_file}")

        try:
            conn = sqlite3.connect(db_file)
            cursor = conn.cursor()

            # 查询交易表
            cursor.execute("""
                SELECT
                    id, pair, is_open, open_date, close_date,
                    open_rate, close_rate, amount, stake_amount,
                    close_profit, close_profit_abs, exit_reason,
                    strategy, timeframe
                FROM trades
                ORDER BY open_date DESC
                LIMIT 50
            """)

            columns = [description[0] for description in cursor.description]

            for row in cursor.fetchall():
                trade = dict(zip(columns, row))
                trades.append(trade)

            conn.close()

        except Exception as e:
            Colors.print_red(f"数据库查询失败：{e}")

        return trades

    def analyze_trades_summary(self, trades: List[Dict[str, Any]]):
        """交易汇总分析"""
        if not trades:
            Colors.print_yellow("没有交易数据可分析")
            return

        self.print_header("交易汇总分析")

        # 基本统计
        total_trades = len(trades)
        closed_trades = [t for t in trades if not t['is_open']]
        open_trades = [t for t in trades if t['is_open']]

        Colors.print_cyan(f"📊 交易统计")
        print(f"  总交易数：{Colors.GREEN}{total_trades}{Colors.NC}")
        print(f"  已平仓：{Colors.GREEN}{len(closed_trades)}{Colors.NC}")
        print(f"  未平仓：{Colors.YELLOW}{len(open_trades)}{Colors.NC}")
        print()

        # 盈亏统计
        if closed_trades:
            profits = [t['close_profit'] for t in closed_trades if t['close_profit'] is not None]
            losses = [p for p in profits if p < 0]
            wins = [p for p in profits if p >= 0]

            Colors.print_cyan(f"💰 盈亏统计")
            if profits:
                total_profit = sum(profits)
                avg_profit = sum(profits) / len(profits)
                max_profit = max(profits)
                min_profit = min(profits)

                print(f"  总盈亏：{Colors.GREEN}{total_profit:.2f}%{Colors.NC}")
                print(f"  平均盈亏：{Colors.GREEN}{avg_profit:.2f}%{Colors.NC}")
                print(f"  最大盈利：{Colors.GREEN}{max_profit:.2f}%{Colors.NC}")
                print(f"  最大亏损：{Colors.RED}{min_profit:.2f}%{Colors.NC}")
                print()

            # 胜率统计
            Colors.print_cyan(f"🎯 胜率统计")
            if len(profits) > 0:
                win_rate = (len(wins) / len(profits)) * 100
                print(f"  胜率：{Colors.GREEN}{win_rate:.2f}%{Colors.NC}")
                print(f"  盈利次数：{Colors.GREEN}{len(wins)}{Colors.NC}")
                print(f"  亏损次数：{Colors.RED}{len(losses)}{Colors.NC}")
                print()

            # 退出原因统计
            Colors.print_cyan(f"🚪 退出原因")
            exit_reasons = {}
            for trade in closed_trades:
                reason = trade['exit_reason'] or 'unknown'
                exit_reasons[reason] = exit_reasons.get(reason, 0) + 1

            for reason, count in sorted(exit_reasons.items(), key=lambda x: x[1], reverse=True):
                print(f"  {reason}: {Colors.GREEN}{count}{Colors.NC}")
            print()

    def analyze_trades_by_pair(self, trades: List[Dict[str, Any]]):
        """按交易对分析"""
        if not trades:
            return

        self.print_header("按交易对分析")

        pair_stats = {}
        for trade in trades:
            pair = trade['pair']
            if pair not in pair_stats:
                pair_stats[pair] = {
                    'count': 0,
                    'profit': 0,
                    'wins': 0,
                    'losses': 0
                }

            pair_stats[pair]['count'] += 1
            if trade['close_profit'] is not None:
                pair_stats[pair]['profit'] += trade['close_profit']
                if trade['close_profit'] >= 0:
                    pair_stats[pair]['wins'] += 1
                else:
                    pair_stats[pair]['losses'] += 1

        Colors.print_cyan(f"💱 交易对表现")
        print(f"{'交易对':<15} {'交易数':<8} {'总盈亏':<10} {'胜率':<10}")
        print("-" * 50)

        for pair, stats in sorted(pair_stats.items(),
                                   key=lambda x: x[1]['count'],
                                   reverse=True):
            total = stats['count']
            win_rate = (stats['wins'] / total * 100) if total > 0 else 0
            profit = stats['profit']

            color = Colors.GREEN if profit >= 0 else Colors.RED
            print(f"{pair:<15} {total:<8} "
                  f"{color}{profit:<10.2f}%{Colors.NC} "
                  f"{win_rate:<10.2f}%")

        print()

    def analyze_trades_by_time(self, trades: List[Dict[str, Any]]):
        """按时间分析"""
        if not trades:
            return

        self.print_header("按时间分析")

        hour_stats = {}
        for trade in trades:
            if trade['open_date']:
                try:
                    dt = datetime.fromisoformat(trade['open_date'].replace('Z', '+00:00'))
                    hour = dt.hour
                    if hour not in hour_stats:
                        hour_stats[hour] = {'count': 0, 'profit': 0}
                    hour_stats[hour]['count'] += 1
                    if trade['close_profit'] is not None:
                        hour_stats[hour]['profit'] += trade['close_profit']
                except:
                    continue

        Colors.print_cyan(f"⏰ 每小时表现")
        print(f"{'时间':<10} {'交易数':<8} {'总盈亏':<10}")
        print("-" * 35)

        for hour in sorted(hour_stats.keys()):
            stats = hour_stats[hour]
            profit = stats['profit']
            color = Colors.GREEN if profit >= 0 else Colors.RED
            print(f"{hour:02d}:00     {stats['count']:<8} "
                  f"{color}{profit:<10.2f}%{Colors.NC}")

        print()

    def analyze_log_entries(self):
        """分析日志条目"""
        self.print_header("日志分析")

        if not self.main_log.exists():
            Colors.print_red("未找到日志文件")
            return

        # 统计日志条目
        log_entries = {
            'INFO': 0,
            'DEBUG': 0,
            'WARNING': 0,
            'ERROR': 0
        }

        with open(self.main_log, 'r', encoding='utf-8', errors='ignore') as f:
            for line in f:
                if ' - INFO - ' in line:
                    log_entries['INFO'] += 1
                elif ' - DEBUG - ' in line:
                    log_entries['DEBUG'] += 1
                elif ' - WARNING - ' in line:
                    log_entries['WARNING'] += 1
                elif ' - ERROR - ' in line:
                    log_entries['ERROR'] += 1

        Colors.print_cyan(f"📋 日志级别统计")
        for level, count in log_entries.items():
            color = Colors.GREEN if level != 'ERROR' else Colors.RED
            print(f"  {level:<10} {color}{count}{Colors.NC}")
        print()

        # 错误分析
        if log_entries['ERROR'] > 0:
            Colors.print_cyan(f"❌ 错误摘要")
            errors = []
            with open(self.main_log, 'r', encoding='utf-8', errors='ignore') as f:
                for line in f:
                    if ' - ERROR - ' in line:
                        # 提取错误信息
                        match = re.search(r'ERROR - (.+)', line)
                        if match:
                            error_msg = match.group(1).strip()
                            errors.append(error_msg)

            # 统计错误类型
            error_types = {}
            for error in errors:
                error_type = error.split(':')[0].strip()
                error_types[error_type] = error_types.get(error_type, 0) + 1

            for error_type, count in sorted(error_types.items(),
                                          key=lambda x: x[1],
                                          reverse=True):
                print(f"  {error_type}: {Colors.RED}{count}{Colors.NC}")
            print()

    def generate_full_report(self):
        """生成完整报告"""
        self.print_header("Freqtrade 交易复盘报告")
        print(f"报告时间：{datetime.now().strftime('%Y-%m-%d %H:%M:%S')}\n")

        # 分析交易
        trades = self.analyze_trades_from_db()
        self.analyze_trades_summary(trades)
        self.analyze_trades_by_pair(trades)
        self.analyze_trades_by_time(trades)

        # 分析日志
        self.analyze_log_entries()

    def export_to_csv(self, trades: List[Dict[str, Any]], output_file: str):
        """导出交易数据到 CSV"""
        if not trades:
            Colors.print_yellow("没有交易数据可导出")
            return

        import csv

        with open(output_file, 'w', newline='', encoding='utf-8') as f:
            writer = csv.DictWriter(f, fieldnames=trades[0].keys())
            writer.writeheader()
            writer.writerows(trades)

        Colors.print_green(f"交易数据已导出到：{output_file}")

    def show_help(self):
        """显示帮助信息"""
        print(f"{Colors.GREEN}=== Freqtrade 复盘分析工具 ==={Colors.NC}\n")
        print("用法：python3 scripts/review_tool.py [选项]\n")
        print("选项：")
        print(f"  {Colors.CYAN}full{Colors.NC}          - 生成完整报告（默认）")
        print(f"  {Colors.CYAN}trades{Colors.NC}        - 分析交易数据")
        print(f"  {Colors.CYAN}pairs{Colors.NC}         - 按交易对分析")
        print(f"  {Colors.CYAN}time{Colors.NC}          - 按时间分析")
        print(f"  {Colors.CYAN}log{Colors.NC}            - 分析日志")
        print(f"  {Colors.CYAN}export{Colors.NC} <文件>  - 导出交易数据到 CSV")
        print(f"  {Colors.CYAN}help{Colors.NC}           - 显示此帮助信息")
        print()


def main():
    """主函数"""
    # 获取项目目录
    script_dir = Path(__file__).parent
    project_dir = script_dir.parent

    # 创建分析器
    reviewer = FreqtradeReviewer(project_dir)

    # 解析命令行参数
    if len(sys.argv) < 2:
        reviewer.generate_full_report()
    else:
        command = sys.argv[1].lower()

        if command == 'help' or command == '-h' or command == '--help':
            reviewer.show_help()
        elif command == 'full':
            reviewer.generate_full_report()
        elif command == 'trades':
            reviewer.print_header("交易数据")
            trades = reviewer.analyze_trades_from_db()
            reviewer.analyze_trades_summary(trades)
        elif command == 'pairs':
            reviewer.print_header("按交易对分析")
            trades = reviewer.analyze_trades_from_db()
            reviewer.analyze_trades_by_pair(trades)
        elif command == 'time':
            reviewer.print_header("按时间分析")
            trades = reviewer.analyze_trades_from_db()
            reviewer.analyze_trades_by_time(trades)
        elif command == 'log':
            reviewer.analyze_log_entries()
        elif command == 'export':
            output_file = sys.argv[2] if len(sys.argv) > 2 else f'trades_export_{datetime.now().strftime("%Y%m%d_%H%M%S")}.csv'
            reviewer.print_header("导出交易数据")
            trades = reviewer.analyze_trades_from_db()
            reviewer.export_to_csv(trades, output_file)
        else:
            Colors.print_red(f"未知命令：{command}")
            reviewer.show_help()
            sys.exit(1)


if __name__ == '__main__':
    main()

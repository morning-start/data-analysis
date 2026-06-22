#!/bin/bash
# =============================================================================
# Quality Check Hook
# 数据分析和代码质量标准检查
# =============================================================================

set -e

echo "🔎 [Data Analysis] Running quality checks..."

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

# 错误计数器
ERRORS=0
WARNINGS=0

# 1. 代码质量检查
check_code_quality() {
    echo ""
    echo "📝 代码质量检查..."

    local python_files=$(find . -name "*.py" -type f ! -path "./.git/*" 2>/dev/null)

    if [ -z "$python_files" ]; then
        echo -e "${YELLOW}ℹ 未找到 Python 文件${NC}"
        return 0
    fi

    while IFS= read -r file; do
        # 检查是否有文档字符串
        if ! grep -q '"""' "$file"; then
            echo -e "${YELLOW}⚠ $file: 缺少文档字符串${NC}"
            ((WARNINGS++))
        fi

        # 检查是否有大量 print 语句（调试代码残留）
        PRINT_COUNT=$(grep -c 'print(' "$file" || true)
        if [ "$PRINT_COUNT" -gt 5 ]; then
            echo -e "${YELLOW}⚠ $file: 大量 print 语句 ($PRINT_COUNT)，可能残留调试代码${NC}"
            ((WARNINGS++))
        fi

        # 检查行长度
        LONG_LINES=$(awk 'length > 120 {print NR": "length}' "$file" | head -5)
        if [ -n "$LONG_LINES" ]; then
            echo -e "${YELLOW}⚠ $file: 存在超过 120 字符的长行${NC}"
            ((WARNINGS++))
        fi

    done <<< "$python_files"
}

# 2. 数据处理最佳实践
check_data_practices() {
    echo ""
    echo "📊 数据处理规范检查..."

    local python_files=$(find . -name "*.py" -type f ! -path "./.git/*" 2>/dev/null)

    while IFS= read -r file; do
        # 检查 pd.read_csv 是否指定了编码
        if grep -q 'pd.read_csv' "$file" && ! grep -q 'encoding=' "$file"; then
            echo -e "${YELLOW}⚠ $file: read_csv 建议显式指定 encoding 参数${NC}"
            ((WARNINGS++))
        fi

        # 检查是否硬编码了路径
        if grep -qE '(C:|/home/|/Users/).*\.(csv|xlsx|json)' "$file"; then
            echo -e "${RED}✗ $file: 检测到硬编码的文件路径${NC}"
            ((ERRORS++))
        fi

        # 检查是否处理了异常
        if grep -q 'pd.read_' "$file" && ! grep -q 'try:' "$file"; then
            echo -e "${YELLOW}⚠ $file: 数据读取建议添加异常处理${NC}"
            ((WARNINGS++))
        fi

    done <<< "$python_files"
}

# 3. 数据目录合规检查
check_data_directory_compliance() {
    echo ""
    echo "🔒 数据目录合规检查..."

    # 检查 data/ 目录下是否有非原始数据特征的文件
    if [ -d "data" ]; then
        local generated_files=$(find data -name "cleaned_*" -o -name "processed_*" -o -name "temp_*" 2>/dev/null)
        if [ -n "$generated_files" ]; then
            echo -e "${RED}✗ data/ 目录包含疑似生成的文件，原始数据应保持只读${NC}"
            echo "$generated_files"
            ((ERRORS++))
        else
            echo -e "${GREEN}✓ data/ 目录仅包含原始数据${NC}"
        fi
    fi

    if [ ! -d "temp" ]; then
        echo -e "${YELLOW}⚠ temp/ 目录不存在（如无需中间数据可忽略）${NC}"
        ((WARNINGS++))
    fi

    return 0
}

# 4. 可视化规范检查
check_visualization_standards() {
    echo ""
    echo "📈 可视化规范检查..."

    local python_files=$(find . -name "*.py" -type f ! -path "./.git/*" 2>/dev/null)

    while IFS= read -r file; do
        if grep -q '\.plot(' "$file" || grep -q '\(plt\|sns\|px\)\.' "$file"; then
            if ! grep -q 'set_title\|title=' "$file"; then
                echo -e "${YELLOW}⚠ $file: 图表建议设置标题${NC}"
                ((WARNINGS++))
            fi

            if ! grep -q 'savefig\|write_image\|to_html' "$file"; then
                echo -e "${YELLOW}⚠ $file: 建议保存图表到文件${NC}"
                ((WARNINGS++))
            fi

            if grep -q 'savefig' "$file" && ! grep -q 'dpi=' "$file"; then
                echo -e "${YELLOW}⚠ $file: savefig 建议设置 dpi>=300${NC}"
                ((WARNINGS++))
            fi
        fi
    done <<< "$python_files"
}

# 5. 分析过程文档完整性检查
check_analysis_docs() {
    echo ""
    echo "📋 分析过程文档检查..."

    local business_report=".data-analysis/business-analysis/business-analysis-report.md"
    if [ -f "$business_report" ]; then
        local missing_sections=()
        for section in "## 1. 业务背景" "## 2. 核心业务问题" "## 3. 业务指标定义"; do
            if ! grep -q "$section" "$business_report"; then
                missing_sections+=("$section")
            fi
        done
        if [ ${#missing_sections[@]} -gt 0 ]; then
            echo -e "${YELLOW}⚠ 业务分析报告缺少: ${missing_sections[*]}${NC}"
            ((WARNINGS++))
        else
            echo -e "${GREEN}✓ 业务分析报告结构完整${NC}"
        fi
    else
        echo -e "${YELLOW}⚠ 未找到业务分析报告 (可选)${NC}"
    fi

    local data_dict=".data-analysis/data-profiling/data-dictionary.md"
    if [ -f "$data_dict" ]; then
        local missing_sections=()
        for section in "## 1. 数据源概览" "## 2. 表结构详情"; do
            if ! grep -q "$section" "$data_dict"; then
                missing_sections+=("$section")
            fi
        done
        if [ ${#missing_sections[@]} -gt 0 ]; then
            echo -e "${YELLOW}⚠ 数据字典缺少: ${missing_sections[*]}${NC}"
            ((WARNINGS++))
        else
            echo -e "${GREEN}✓ 数据字典结构完整${NC}"
        fi
    else
        echo -e "${YELLOW}⚠ 未找到数据字典 (可选)${NC}"
    fi
}

# 6. 报告完整性检查
check_report_completeness() {
    echo ""
    echo "📋 报告完整性检查..."

    local report_files=$(find . -name "*report*.md" -o -name "*report*.html" 2>/dev/null)

    for report in $report_files; do
        local missing_sections=()

        for section in "## 方法" "## 结果" "## 结论" "## 建议"; do
            if ! grep -q "$section" "$report"; then
                missing_sections+=("$section")
            fi
        done

        if [ ${#missing_sections[@]} -gt 0 ]; then
            echo -e "${YELLOW}⚠ $report: 缺少章节: ${missing_sections[*]}${NC}"
            ((WARNINGS++))
        else
            echo -e "${GREEN}✓ $report: 结构完整${NC}"
        fi
    done
}

# 主执行流程
main() {
    echo "=========================================="
    echo "  Data Analysis - Quality Check"
    echo "=========================================="

    check_code_quality
    check_data_practices
    check_data_directory_compliance
    check_visualization_standards
    check_analysis_docs
    check_report_completeness

    echo ""
    echo "=========================================="
    echo "  检查结果汇总"
    echo "=========================================="
    echo -e "${RED}错误: $ERRORS${NC}"
    echo -e "${YELLOW}警告: $WARNINGS${NC}"

    if [ "$ERRORS" -gt 0 ]; then
        echo -e "${RED}❌ 存在必须修复的错误${NC}"
        exit 1
    elif [ "$WARNINGS" -gt 0 ]; then
        echo -e "${YELLOW}⚠️ 存在警告，建议修复${NC}"
        exit 0
    else
        echo -e "${GREEN}✅ 质量检查全部通过${NC}"
        exit 0
    fi
}

main

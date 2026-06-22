#!/bin/bash
# =============================================================================
# Pre-Analysis Hook
# 在数据分析开始前自动执行的环境检查
# =============================================================================

set -e

echo "🔍 [Data Analysis] Running pre-analysis checks..."

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# 1. Python 环境检查
check_python() {
    if command -v python3 &> /dev/null; then
        PYTHON_VERSION=$(python3 --version 2>&1 | awk '{print $2}')
        echo -e "${GREEN}✓ Python 版本: $PYTHON_VERSION${NC}"

        # 检查最低版本要求 (3.9+)
        MIN_VERSION="3.9"
        if [ "$(printf '%s\n' "$MIN_VERSION" "$PYTHON_VERSION" | sort -V | head -n1)" = "$MIN_VERSION" ]; then
            return 0
        else
            echo -e "${RED}✗ Python 版本过低，需要 >= $MIN_VERSION${NC}"
            return 1
        fi
    else
        echo -e "${RED}✗ 未找到 Python 环境${NC}"
        return 1
    fi
}

# 2. 核心依赖检查
check_dependencies() {
    echo ""
    echo "📦 检查核心依赖..."

    local required_packages=("pandas" "numpy" "matplotlib")
    local missing_packages=()

    for pkg in "${required_packages[@]}"; do
        if python3 -c "import ${pkg}" 2>/dev/null; then
            PKG_VERSION=$(python3 -c "import ${pkg}; print(${pkg}.__version__)")
            echo -e "${GREEN}✓ ${pkg}: $PKG_VERSION${NC}"
        else
            echo -e "${RED}✗ ${pkg}: 未安装${NC}"
            missing_packages+=("$pkg")
        fi
    done

    if [ ${#missing_packages[@]} -gt 0 ]; then
        echo ""
        echo -e "${YELLOW}⚠ 缺失的依赖包: ${missing_packages[*]}${NC}"
        echo "安装命令: pip install ${missing_packages[*]}"
        return 1
    fi

    return 0
}

# 3. 数据文件验证
validate_data_file() {
    local data_file="$1"

    if [ -z "$data_file" ]; then
        echo -e "${YELLOW}ℹ 未指定数据文件，跳过验证${NC}"
        return 0
    fi

    echo ""
    echo "📄 验证数据文件: $data_file"

    if [ ! -f "$data_file" ]; then
        echo -e "${RED}✗ 数据文件不存在: $data_file${NC}"
        return 1
    fi

    # 获取文件大小
    FILE_SIZE=$(stat -f%z "$data_file" 2>/dev/null || stat -c%s "$data_file" 2>/dev/null)
    FILE_SIZE_MB=$((FILE_SIZE / 1024 / 1024))

    echo -e "${GREEN}✓ 文件存在，大小: ${FILE_SIZE_MB}MB${NC}"

    # 检查文件是否在 data/ 目录下
    if [[ "$data_file" == data/* ]]; then
        echo -e "${GREEN}✓ 文件位于 data/ 只读保护区${NC}"
    fi

    # 文件大小警告 (>100MB)
    if [ "$FILE_SIZE_MB" -gt 100 ]; then
        echo -e "${YELLOW}⚠ 警告: 文件较大 (${FILE_SIZE_MB}MB)，可能需要更多内存${NC}"
    fi

    return 0
}

# 4. 输出目录检查
check_output_dirs() {
    echo ""
    echo "📁 检查输出目录..."

    local dirs=("data" "temp" "output" "reports" "figures" ".data-analysis")

    for dir in "${dirs[@]}"; do
        if [ ! -d "$dir" ]; then
            mkdir -p "$dir"
            echo -e "${YELLOW}→ 创建目录: $dir/${NC}"
        else
            echo -e "${GREEN}✓ 目录已存在: $dir/${NC}"
        fi
    done

    # 创建 .data-analysis 子目录
    mkdir -p ".data-analysis/business-analysis"
    mkdir -p ".data-analysis/data-profiling"
    mkdir -p ".data-analysis/exploration"
    mkdir -p ".data-analysis/cleaning"
    mkdir -p ".data-analysis/analysis"
    mkdir -p ".data-analysis/visualization"

    return 0
}

# 5. 数据目录安全验证
check_data_integrity() {
    echo ""
    echo "🔒 验证数据目录安全..."

    if [ -d "data" ]; then
        local file_count=$(find data -type f 2>/dev/null | wc -l)
        echo -e "${GREEN}✓ data/ 目录存在，包含 $file_count 个文件（只读保护区）${NC}"
    else
        echo -e "${YELLOW}⚠ data/ 目录不存在，创建空目录${NC}"
        mkdir -p "data"
    fi

    if [ -d "temp" ]; then
        local temp_files=$(find temp -type f 2>/dev/null | wc -l)
        echo -e "${GREEN}✓ temp/ 目录存在，当前 $temp_files 个临时文件${NC}"
    fi

    return 0
}

# 6. 前置文档检查（可选）
check_prerequisite_docs() {
    echo ""
    echo "📋 检查前置文档..."

    if [ ! -f ".data-analysis/business-analysis/business-analysis-report.md" ]; then
        echo -e "${YELLOW}⚠ 未找到业务分析文档，建议先运行 business-analysis${NC}"
    else
        echo -e "${GREEN}✓ 业务分析文档已存在${NC}"
    fi

    if [ ! -f ".data-analysis/data-profiling/data-dictionary.md" ]; then
        echo -e "${YELLOW}⚠ 未找到数据字典，建议先运行 data-profiling${NC}"
    else
        echo -e "${GREEN}✓ 数据字典已存在${NC}"
    fi

    return 0
}

# 主执行流程
main() {
    local data_file="${1:-}"

    echo "=========================================="
    echo "  Data Analysis - Pre-Analysis Checks"
    echo "=========================================="
    echo ""

    local all_passed=true

    # 执行各项检查
    check_python || all_passed=false
    check_dependencies || all_passed=false
    validate_data_file "$data_file" || all_passed=false
    check_output_dirs || all_passed=false
    check_data_integrity || all_passed=false
    check_prerequisite_docs || all_passed=false

    echo ""
    echo "=========================================="
    if [ "$all_passed" = true ]; then
        echo -e "${GREEN}✅ 所有检查通过，可以开始分析${NC}"
        exit 0
    else
        echo -e "${RED}❌ 部分检查未通过，请修复后重试${NC}"
        exit 1
    fi
}

# 执行
main "$@"

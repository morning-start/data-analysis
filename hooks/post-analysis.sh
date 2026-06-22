#!/bin/bash
# =============================================================================
# Post-Analysis Hook
# 数据分析完成后的清理和归档操作
# =============================================================================

set -e

echo "📊 [Data Analysis] Running post-analysis cleanup..."

# 颜色定义
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# 1. 整理输出文件
organize_outputs() {
    echo ""
    echo "📂 整理输出文件..."
    
    local timestamp=$(date +"%Y%m%d_%H%M%S")
    local archive_dir="archives/analysis_${timestamp}"
    
    # 创建归档目录
    mkdir -p "$archive_dir"
    
    # 移动生成的文件（如果存在）
    for pattern in "*.csv" "*.png" "*.html" "*.md"; do
        if compgen -G "$pattern" > /dev/null 2>&1; then
            mv $pattern "$archive_dir/" 2>/dev/null || true
            echo -e "${GREEN}  → 归档: $pattern${NC}"
        fi
    done
    
    # 归档 .data-analysis 过程文档
    if [ -d ".data-analysis" ]; then
        mkdir -p "$archive_dir/.data-analysis"
        cp -r ".data-analysis/" "$archive_dir/.data-analysis/" 2>/dev/null || true
        echo -e "${GREEN}  → 归档: .data-analysis/${NC}"
    fi

    echo -e "${BLUE}📦 归档位置: $archive_dir/${NC}"
}

# 2. 生成分析摘要
generate_summary() {
    local summary_file="output/analysis_summary_$(date +"%Y%m%d").md"

    cat > "$summary_file" << EOF
# 分析摘要

## 基本信息
- **分析时间**: $(date)
- **数据源**: 待填充
- **分析类型**: 待填充

## 前置文档
- 业务分析: .data-analysis/business-analysis/business-analysis-report.md
- 数据字典: .data-analysis/data-profiling/data-dictionary.md

## 主要发现
<!-- 由 agent 自动填充 -->

## 生成的图表
<!-- 列出所有生成的可视化 -->

## 建议
<!-- 基于分析结果的建议 -->
EOF

    echo -e "${GREEN}✓ 生成摘要文件: $summary_file${NC}"
}

# 3. 清理临时文件
cleanup_temp() {
    echo ""
    echo "🧹 清理临时文件..."
    
    local temp_patterns=(
        "__pycache__"
        "*.pyc"
        ".ipynb_checkpoints"
        "*.tmp"
        "~$*"
    )
    
    for pattern in "${temp_patterns[@]}"; do
        if compgen -G "$pattern" > /dev/null 2>&1; then
            rm -rf $pattern
            echo -e "${YELLOW}  → 清理: $pattern${NC}"
        fi
    done
}

# 4. 资源使用报告
resource_report() {
    echo ""
    echo "💾 资源使用统计..."
    
    if [ -d "output" ]; then
        OUTPUT_SIZE=$(du -sh output 2>/dev/null | cut -f1)
        echo -e "${GREEN}  输出目录大小: $OUTPUT_SIZE${NC}"
    fi
    
    if [ -d "figures" ]; then
        FIGURES_COUNT=$(find figures -type f 2>/dev/null | wc -l)
        echo -e "${GREEN}  图表数量: $FIGURES_COUNT${NC}"
    fi
}

# 主执行流程
main() {
    echo "=========================================="
    echo "  Data Analysis - Post-Analysis Cleanup"
    echo "=========================================="
    
    organize_outputs
    generate_summary
    cleanup_temp
    resource_report
    
    echo ""
    echo "=========================================="
    echo -e "${GREEN}✅ 后处理完成${NC}"
    echo "=========================================="
}

main

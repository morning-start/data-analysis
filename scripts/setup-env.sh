#!/bin/bash
# =============================================================================
# 环境初始化脚本
# 用于设置数据分析所需的 Python 环境
# =============================================================================

set -e

echo "🚀 [Data Analysis] 初始化环境..."

# 颜色定义
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

# 1. 检查并创建虚拟环境（推荐）
setup_venv() {
    if [ ! -d "venv" ]; then
        echo ""
        echo "📦 创建 Python 虚拟环境..."
        python3 -m venv venv
        echo -e "${GREEN}✓ 虚拟环境创建成功${NC}"
    else
        echo -e "${GREEN}✓ 虚拟环境已存在${NC}"
    fi
    
    echo ""
    echo -e "${YELLOW}提示: 激活环境命令:${NC}"
    echo "  source venv/bin/activate  # Linux/Mac"
    echo "  venv\\Scripts\\activate     # Windows"
}

# 2. 安装核心依赖
install_dependencies() {
    echo ""
    echo "📥 安装核心依赖..."
    
    pip install --upgrade pip
    
    # 核心依赖
    pip install pandas numpy matplotlib seaborn scipy jupyter
    
    # 可选依赖（增强功能）
    echo ""
    echo -e "${yellow}是否安装可选依赖？(交互式可视化、ML等)[y/N]${NC}"
    read -r install_optional
    
    if [ "$install_optional" = "y" ] || [ "$install_optional" = "Y" ]; then
        pip install plotly dash scikit-learn statsmodels
        echo -e "${GREEN}✓ 可选依赖安装完成${NC}"
    fi
    
    echo -e "${GREEN}✓ 核心依赖安装完成${NC}"
}

# 3. 创建目录结构
create_directories() {
    echo ""
    echo "📁 创建项目目录..."
    
    local dirs=(
        "output"
        "reports"
        "figures"
        "logs"
        "archives"
        "data/raw"
        "data/processed"
        "notebooks"
        "tests"
    )
    
    for dir in "${dirs[@]}"; do
        mkdir -p "$dir"
        # 创建 .gitkeep 保持空目录
        touch "$dir/.gitkeep"
    done
    
    echo -e "${GREEN}✓ 目录结构创建完成${NC}"
}

# 4. 创建配置文件
create_config() {
    echo ""
    echo "⚙️  创建配置文件..."
    
    # Jupyter 配置
    mkdir -p ~/.jupyter
    cat > ~/.jupyter/jupyter_notebook_config.py << 'EOF'
c.NotebookApp.browser = ''
c.NotebookApp.ip = 'localhost'
c.NotebookApp.port = 8888
c.NotebookApp.open_browser = True
EOF
    
    # matplotlib 中文字体配置提示
    cat > setup_matplotlib_chinese.py << 'PYEOF'
"""配置 matplotlib 支持中文显示"""
import matplotlib.pyplot as plt
import os

# Windows
if os.name == 'nt':
    plt.rcParams['font.sans-serif'] = ['SimHei', 'Microsoft YaHei', 'KaiTi']
# macOS
elif os.name == 'posix' and 'darwin' in os.uname().sysname.lower():
    plt.rcParams['font.sans-serif'] = ['Arial Unicode MS', 'Heiti TC']
# Linux
else:
    plt.rcParams['font.sans-serif'] = ['WenQuanYi Micro Hei', 'DejaVu Sans']

plt.rcParams['axes.unicode_minus'] = False
print("✓ matplotlib 中文字体配置完成")
PYEOF
    
    echo -e "${GREEN}✓ 配置文件创建完成${NC}"
}

# 5. Git Hooks 安装
install_hooks() {
    echo ""
    echo "🪝 安装 Git Hooks..."
    
    # 复制 hooks 到 .git/hooks
    if [ -d ".git" ]; then
        cp hooks/pre-analysis.sh .git/hooks/pre-commit 2>/dev/null || true
        cp hooks/quality-check.sh .git/hooks/pre-push 2>/dev/null || true
        chmod +x .git/hooks/* 2>/dev/null || true
        echo -e "${GREEN}✓ Git Hooks 安装完成${NC}"
        echo "  - pre-commit: 运行 pre-analysis 检查"
        echo "  - pre-push: 运行 quality-check"
    else
        echo -e "${YELLOW}⚠ 未检测到 Git 仓库，跳过 Hooks 安装${NC}"
        echo "  运行 git init 后再次执行此脚本"
    fi
}

# 6. 验证安装
verify_installation() {
    echo ""
    echo "🔍 验证安装..."
    
    python3 << 'EOF'
import sys

packages = [
    ('pandas', '1.3.0'),
    ('numpy', '1.21.0'),
    ('matplotlib', '3.4.0'),
    ('seaborn', '0.11.0'),
    ('scipy', '1.7.0')
]

all_ok = True
for pkg, min_ver in packages:
    try:
        mod = __import__(pkg)
        ver = mod.__version__
        print(f"  ✓ {pkg}: {ver}")
    except ImportError:
        print(f"  ✗ {pkg}: 未安装")
        all_ok = False

if all_ok:
    print("\n✅ 所有依赖安装成功!")
else:
    print("\n❌ 部分依赖缺失，请重新运行安装步骤")
    sys.exit(1)
EOF
}

# 主流程
main() {
    echo "=========================================="
    echo "  Data Analysis - Environment Setup"
    echo "=========================================="
    echo ""
    
    create_directories
    setup_venv
    install_dependencies
    create_config
    install_hooks
    verify_installation
    
    echo ""
    echo "=========================================="
    echo -e "${GREEN}🎉 环境初始化完成！${NC}"
    echo "=========================================="
    echo ""
    echo "下一步:"
    echo "  1. 激活虚拟环境: source venv/bin/activate"
    echo "  2. 开始分析: 将数据文件放入 data/raw/"
    echo "  3. 运行示例: python scripts/example_analysis.py"
    echo ""
}

main "$@"

# Python 数据分析生态系统参考

## 核心库速查

### pandas

```python
import pandas as pd

# 数据读取
df = pd.read_csv('file.csv', encoding='utf-8')
df = pd.read_excel('file.xlsx', sheet_name='Sheet1')
df = pd.read_json('file.json')

# 数据探索
df.head()           # 前5行
df.info()           # 数据类型和非空值
df.describe()       # 描述性统计
df.shape            # 维度 (行, 列)
df.dtypes           # 各列类型

# 数据选择
df['column']                    # 单列
df[['col1', 'col2']]            # 多列
df.loc[condition]               # 条件筛选
df.iloc[0:5, 0:3]               # 位置索引

# 数据清洗
df.dropna()                     # 删除缺失值
df.fillna(value)                # 填充缺失值
df.drop_duplicates()            # 删除重复值
df.rename(columns={})           # 重命名列

# 数据转换
df['new_col'] = df['col'].apply(func)  # 应用函数
pd.get_dummies(df['cat_col'])          # 独热编码
df.groupby('col').mean()              # 分组聚合
df.pivot_table(...)                   # 透视表

# 数据导出
df.to_csv('output.csv', index=False)
df.to_excel('output.xlsx', index=False)
```

### numpy

```python
import numpy as np

# 数组创建
arr = np.array([1, 2, 3])
zeros = np.zeros((3, 3))
ones = np.ones((2, 4))
range_arr = np.arange(0, 10, 2)
linspace = np.linspace(0, 1, 100)

# 统计函数
np.mean(arr)         # 均值
np.median(arr)       # 中位数
np.std(arr)          # 标准差
np.var(arr)          # 方差
np.percentile(arr, 25)  # 分位数
np.corrcoef(x, y)   # 相关系数

# 数组操作
arr.reshape(2, 3)    # 重塑
arr.T                # 转置
np.concatenate([a, b])  # 合并
```

### matplotlib / seaborn

```python
import matplotlib.pyplot as plt
import seaborn as sns

# 设置样式
plt.style.use('seaborn-v0_8-whitegrid')
sns.set_palette('husl')

# 基础图表
fig, ax = plt.subplots(figsize=(10, 6))

# 折线图
ax.plot(x, y, label='系列', linewidth=2)

# 柱状图
ax.bar(categories, values)

# 散点图
ax.scatter(x, y, alpha=0.6, s=100)

# 直方图
ax.hist(data, bins=30, edgecolor='black')

# 箱线图
sns.boxplot(data=df, x='category', y='value')

# 热力图
sns.heatmap(correlation_matrix, annot=True, cmap='coolwarm')

# 必须设置
ax.set_title('标题', fontsize=14, fontweight='bold')
ax.set_xlabel('X轴标签')
ax.set_ylabel('Y轴标签')
ax.legend()

plt.tight_layout()
plt.savefig('figure.png', dpi=300, bbox_inches='tight')
```

### scipy (统计分析)

```python
from scipy import stats

# t检验
t_stat, p_value = stats.ttest_ind(group1, group2)

# 方差分析
f_stat, p_value = stats.f_oneway(*groups)

# 卡方检验
chi2, p_value, dof, expected = stats.chi2_contingency(table)

# 正态检验
stat, p_value = stats.shapiro(data)

# 相关检验
r, p_value = stats.pearsonr(x, y)
rho, p_value = stats.spearmanr(x, y)
```

## 最佳实践

### 1. 性能优化
```python
# 大文件分块读取
chunk_iter = pd.read_csv('large_file.csv', chunksize=10000)
for chunk in chunk_iter:
    process(chunk)

# 使用适当的数据类型
dtypes = {
    'id': 'int32',
    'category': 'category',
    'amount': 'float32'
}
df = pd.read_csv('file.csv', dtype=dtypes)
```

### 2. 代码可读性
```python
# 使用方法链（适度）
result = (df
    .dropna(subset=['important_col'])
    .assign(new_col=lambda x: x['col1'] * x['col2'])
    .groupby('category')
    .agg({'value': ['mean', 'std', 'count']})
)

# 有意义的变量名
customer_monthly_spend = df.groupby('customer_id')['amount'].sum()
```

### 3. 错误处理
```python
def safe_read_csv(filepath: str) -> pd.DataFrame:
    """安全读取 CSV 文件，尝试多种编码"""
    encodings = ['utf-8', 'gbk', 'latin1']
    
    for encoding in encodings:
        try:
            return pd.read_csv(filepath, encoding=encoding)
        except UnicodeDecodeError:
            continue
    
    raise ValueError(f"无法读取文件: {filepath}")
```

## 常见问题快速修复

| 问题 | 解决方案 |
|------|----------|
| `SettingWithCopyWarning` | 使用 `.copy()` 创建副本 |
| 内存不足 | 使用 `dtype` 优化或分块读取 |
| 显示不全 | `pd.set_option('display.max_columns', None)` |
| 中文乱码 | `plt.rcParams['font.sans-serif'] = ['SimHei']` |
| 科学计数法 | `pd.options.display.float_format = '{:.2f}'.format` |

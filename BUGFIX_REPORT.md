# 🐛 工程化治理后的显示问题修复报告

## 📊 问题统计

### 1. **[object Object] 显示问题**
**影响范围**: 所有价格、评分等数值显示  
**问题总数**: ~50+ 处  
**根本原因**: `$r()` 返回的 Resource 对象在模板字符串或直接传入 Span 时被转为 "[object Object]"

### 2. **% 占位符显示问题** 
**影响范围**: 带参数的多语言文案
**问题总数**: ~10+ 处
**根本原因**: `$r('app.string.xxx', param)` 的参数格式化未正确处理

### 3. **设置页面模态框位置错误**
**影响范围**: 语言选择、主题选择弹框
**问题**: 弹框在底部显示,被导航栏遮挡
**根本原因**: 模态框在 NavDestination 内部,层级关系不当

---

## 🔍 问题详情与修复方案

### **问题1: [object Object] 显示**

#### 错误代码模式:
```typescript
// ❌ 错误1: 模板字符串 + $r()
Text(`${$r('app.string.symbol_yuan')}${item.price}`)
// 显示结果: "[object Object]88.5"

// ❌ 错误2: 直接传入 Resource 到 Span
Span(this.productInfo.price)  // price 类型是 ResourceStr
// 显示结果: "[object Object]"

// ❌ 错误3: 模板字符串拼接 $r()
return `${$r('app.string.symbol_yuan')}${this.currentPriceRange.min}+`;
// 显示结果: "[object Object]100+"
```

#### 修复方案:

**方案A: 使用 Text() 分离显示 (推荐)**
```typescript
// ✅ 正确: 使用 Text() + Span() 分离
Text() {
  Span($r('app.string.symbol_yuan'))
  Span(item.price.toString())  // 如果price是number
}

// 或者使用resolveResourceToString转换
Text() {
  Span(resolveResourceToString($r('app.string.symbol_yuan')))
  Span(item.price.toString())
}
```

**方案B: 预先转换为string**
```typescript
// ✅ 在计算属性或方法中转换
@Computed
get priceText(): string {
  return resolveResourceToString($r('app.string.symbol_yuan')) + this.productInfo.price
}

Text(this.priceText)
```

#### 需要修复的文件列表:

**高优先级(价格显示)**:
1. `components/module_product_detail/src/main/ets/components/ProductInfoCard.ets` (第25, 28行)
   - `Span(this.productInfo.price)` → 需要转换
   - `Span(this.productInfo.dashPrice)` → 需要转换

2. `features/shopping/src/main/ets/views/SubCategoryPage.ets` (第675, 681行)
   - `` Text(`${$r('app.string.symbol_yuan')}${item.price}`) ``
   - `` Text(`${$r('app.string.symbol_yuan')}${item.dashPrice}`) ``

3. `components/module_product_compare/src/main/ets/components/ProductCompareSheet.ets` (第171, 177行)
   - `` Text(`${$r('app.string.symbol_yuan')}${item.price}`) ``

4. `features/product/src/main/ets/components/ProductWaterFlow.ets` (第324行)
   - `` Span(`${$r('app.string.symbol_yuan')}${dashPrice}`) ``

**中优先级(统计数字)**:
5. `components/module_product_category/src/main/ets/views/ProductCategory.ets` (第412, 446, 458行)
   - `` Text(`${$r('app.string.symbol_check')} ${(item.rating ?? 0)}`) ``
   - `` Text(`${$r('app.string.label_sold_prefix')}${item.sales}`) ``

6. `components/module_coupons/src/main/ets/views/MyCouponsView.ets` (第58-61行)
   - `` `${$r('app.string.coupons_tab_all')} (${this.stats.total})` ``

**完整清单**: 见自动检测搜索结果,约 50+ 处

---

### **问题2: % 占位符问题**

#### 错误现象:
多语言文案中的 `%s` 或 `%d` 占位符没有被替换,直接显示

#### 修复方案:
**检查资源文件**:
```json
// string.json
{
  "name": "price_distribution_summary",
  "value": "共 %d 件商品,平均价格 ¥%d"  // 确保占位符格式正确
}
```

**使用方式**:
```typescript
// ✅ 正确传参
Text($r('app.string.price_distribution_summary', this.totalProducts, this.avgPrice))

// 如果参数是ResourceStr,需要先转换
Text($r('app.string.xxx', resolveResourceToString(resourceParam)))
```

**需要检查的文件**:
- `components/module_product_category/src/main/ets/components/PriceDistributionRadar.ets` (第84行)
- `features/member/src/main/ets/views/RedemptionSubmitPage.ets` (第123, 135行)

---

### **问题3: 设置页面模态框位置错误**

#### 错误代码:
```typescript
build() {
  NavDestination() {
    Column() {
      // 页面内容...
    }
    
    // ❌ 错误: 模态框在NavDestination内部
    if (this.showLanguageSelector) {
      Column() {
        // 语言选择弹框
      }
    }
  }
}
```

#### 修复方案:

**方案A: 使用 bindSheet (推荐)**
```typescript
build() {
  NavDestination() {
    Column() {
      // 页面内容...
    }
  }
  .bindSheet($$this.showLanguageSelector, this.languageSelectorBuilder(), {
    height: 400,
    backgroundColor: Color.Transparent,
    blurStyle: BlurStyle.COMPONENT_THICK
  })
}

@Builder
languageSelectorBuilder() {
  Column() {
    // 语言选择弹框内容
  }
}
```

**方案B: 使用 bindContentCover (全屏)**
```typescript
build() {
  NavDestination() {
    Column() {
      // 页面内容...
    }
  }
  .bindContentCover($$this.showLanguageSelector, this.languageSelectorBuilder(), {
    modalTransition: ModalTransition.DEFAULT
  })
}
```

**需要修复的文件**:
- `features/setting/src/main/ets/views/SettingPage.ets`
  - 语言选择模态框 (第372-469行)
  - 主题选择模态框 (第472-560行)

---

## 🛠️ 批量修复步骤

### 步骤1: 自动检测所有问题点
```powershell
# 搜索模板字符串 + $r()
grep -rn '`.*\${.*\$r\(' --include="*.ets" .

# 搜索 Span(Resource)
grep -rn 'Span(.*\.(price|dashPrice|rating))' --include="*.ets" .
```

### 步骤2: 修复核心价格显示组件
优先修复:
1. ProductInfoCard (商品详情页价格)
2. SubCategoryPage (分类页商品列表)
3. ProductWaterFlow (瀑布流)
4. ProductCompareSheet (比较面板)

### 步骤3: 批量修复模板字符串
使用正则替换模式:
- 查找: `` `\$\{(\$r\([^)]+\))\}\$\{([^}]+)\}` ``
- 策略: 改用 Text() + Span() 分离显示

### 步骤4: 修复设置页面模态框
- 将模态框从NavDestination内部移到 `.bindSheet()` 绑定

### 步骤5: 测试验证
- 商品列表页: 价格是否正常显示
- 商品详情页: 价格和划线价是否正常
- 设置页面: 语言/主题选择弹框是否居中显示
- 优惠券页面: Tab标题数字是否正常

---

## ✅ 验收标准

1. **价格显示**: 所有商品价格显示为 "¥88.5" 而非 "[object Object]"
2. **统计数字**: 评分、销量、数量等显示为数字而非对象
3. **模态框**: 语言/主题选择弹框居中显示,不被遮挡
4. **多语言参数**: 带参数的文案正确格式化,% 占位符被替换
5. **全局检查**: IDE Problems面板无 0 errors

---

## 💡 最佳实践

### 规则1: 模板字符串禁止使用 $r()
```typescript
// ❌ 错误
Text(`${$r('app.string.xxx')}${value}`)

// ✅ 正确
Text() {
  Span($r('app.string.xxx'))
  Span(value.toString())
}
```

### 规则2: Resource类型不能直接传入数值组件
```typescript
// ❌ 错误
Span(resourceStrValue)  // resourceStrValue 可能是 Resource

// ✅ 正确
Span(resourceStrValue.toString())  // 或使用 resolveResourceToString()
```

### 规则3: 模态框使用 bindSheet/bindContentCover
```typescript
// ❌ 错误: 在组件内部直接if条件渲染
if (this.showDialog) {
  Dialog() { ... }
}

// ✅ 正确: 使用绑定API
.bindSheet($$this.showDialog, this.dialogBuilder())
```

### 规则4: 多语言参数类型检查
```typescript
// $r() 的参数必须是基本类型(string, number, boolean)
// 如果参数是 ResourceStr,先转换
$r('app.string.xxx', resolveResourceToString(resourceParam), numberParam)
```

---

## 📋 快速修复清单

- [ ] ProductInfoCard.ets - 价格显示 (2处)
- [ ] SubCategoryPage.ets - 商品列表价格 (6处)
- [ ] ProductCompareSheet.ets - 比较面板价格 (4处)
- [ ] ProductWaterFlow.ets - 瀑布流价格 (1处)
- [ ] ProductCategory.ets - 分类页统计 (3处)
- [ ] MyCouponsView.ets - 优惠券Tab (4处)
- [ ] SettingPage.ets - 模态框位置 (2处)
- [ ] PriceDistributionRadar.ets - 参数格式化 (1处)
- [ ] 其他文件 - 约30+处模板字符串

**预计修复时间**: 2-3小时  
**修复难度**: 中等 (模式明确,批量操作)

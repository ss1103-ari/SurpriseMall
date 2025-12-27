# 国际化修复清单

## 当前已知问题汇总

根据用户反馈,以下区域存在国际化问题:

### 1. 购物车页面 (Shopping Cart)
- [ ] **商品标题**: 使用硬编码中文
- [ ] **运费险｜7天无理由**: 服务描述使用硬编码
- [ ] **商品规格**: SKU描述使用硬编码(如"粉色;160/80A")

**涉及文件**:
- `components/module_shopping_cart/src/main/ets/http/MockProductData.ets`
- `commons/lib_network/src/main/ets/httpsmock/mockdata/MockProductData.ets`

### 2. Toast提示语 (Toast Messages)
- [ ] **添加购物车成功**: "成功添加到购物车"
- [ ] **收藏商品**: "已收藏"
- [ ] **取消收藏成功**: "已取消收藏"
- [ ] **多件商品添加购物车**: "成功添加X件商品到购物车"

**涉及文件**:
- 搜索所有 `promptAction.showToast` 或 `showToast` 调用

### 3. 订单确认页面 (Order Confirmation)
- [ ] **配送服务**: "快递发货" 显示中文
- [ ] **自提**: "到店自提" 显示中文
- [ ] **运费险**: 显示 `[object Object]`(ResourceStr转换问题)
- [ ] **商品图片**: 显示为空

**涉及文件**:
- `features/order/src/main/ets/views/OrderSubmitPage.ets`
- `commons/lib_network/src/main/ets/httpsmock/mockdata/MockOrderData.ets`

### 4. 商品分享模态框 (Share Modal)
- [ ] **生成海报**: 按钮文字中文
- [ ] **复制链接**: 按钮文字中文

**涉及文件**:
- `components/module_product_share/src/main/ets/views/ProductShare.ets`

### 5. 优惠券页面 (Coupons Page)
- [ ] **Tab标签**: "全部"、"待使用"、"已使用"、"已过期"
- [ ] **优惠券名称**: 使用中文Mock数据
- [ ] **详细信息**: "消费金额达到指定标准即可享受减免"
- [ ] **优惠时间**: 时间描述
- [ ] **优惠方式**: "满减"、"折扣"等
- [ ] **按钮**: "立即使用"
- [ ] **状态标签**: "已使用" 右上角标签
- [ ] **统计盒子**: 顶部统计优惠券数量的区域设计问题

**涉及文件**:
- `components/module_coupons/src/main/ets/views/MyCoupons.ets`
- `commons/lib_network/src/main/ets/httpsmock/mockdata/MockCouponData.ets`

### 6. 商品对比功能 (Product Compare)
- [ ] **商品名称**: 对比页面商品名显示中文
- [ ] **添加提示**: "成功添加X件商品到购物车"

**涉及文件**:
- `components/module_product_compare/src/main/ets/views/ProductCompare.ets`

### 7. 消息通知 (Notifications)
- [ ] **相对时间**: "刚刚" 显示中文
- [ ] **消息分类**: "系统通知"、"活动通知"、"物流通知"等标题

**涉及文件**:
- `components/module_notice_center/src/main/ets/views/NoticeCenter.ets`
- `commons/lib_network/src/main/ets/httpsmock/mockdata/MockNoticeData.ets`

---

## 问题根源分析

### 主要原因:
1. **硬编码字符串**: Mock数据中直接使用中文字符串
2. **resolveResourceToString误用**: 在初始化时固化了当前语言
3. **ResourceStr未正确传递**: 某些组件接收string而非ResourceStr
4. **图片路径问题**: 订单页面商品图可能是路径问题

### 修复策略:
1. **Mock数据改造**: 将所有Mock数据的文本字段改为ResourceStr类型
2. **资源文件完善**: 确保所有文本都有对应的中英文资源
3. **组件类型修正**: 将string类型改为ResourceStr类型
4. **移除固化调用**: 去除初始化时的resolveResourceToString

---

## 修复优先级

### P0 (高优先级 - 影响核心功能)
1. 订单确认页面的配送服务和商品信息
2. 购物车商品标题和服务描述
3. Toast提示语(用户反馈频繁)

### P1 (中优先级 - 影响用户体验)
1. 优惠券完整国际化
2. 商品对比功能
3. 商品分享模态框

### P2 (低优先级 - 边缘场景)
1. 消息通知时间显示
2. 优惠券统计盒子样式

---

## 需要的资源字符串(待添加到string.json)

### 配送相关:
```json
{
  "name": "shipping_method_express",
  "value": "Express Delivery" / "快递发货"
},
{
  "name": "shipping_method_pickup",
  "value": "Store Pickup" / "到店自提"
}
```

### 分享相关:
```json
{
  "name": "share_generate_poster",
  "value": "Generate Poster" / "生成海报"
},
{
  "name": "share_copy_link",
  "value": "Copy Link" / "复制链接"
}
```

### 时间相关:
```json
{
  "name": "time_just_now",
  "value": "Just now" / "刚刚"
},
{
  "name": "time_minutes_ago",
  "value": "%d minutes ago" / "%d分钟前"
}
```

---

## 建议

由于问题数量较多,建议采取以下步骤:

1. **先修复P0问题**: 订单和购物车是核心交易流程
2. **批量处理Mock数据**: 统一改造所有Mock数据文件
3. **创建工具脚本**: 自动检测hardcoded字符串
4. **建立review流程**: 新代码必须检查国际化

是否需要我开始逐个修复这些问题?

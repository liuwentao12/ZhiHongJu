# 路由跳转测试指南

## 页面路由结构
- **Index** (登录页) → `router.pushUrl({ url: 'pages/Home' })`
- **Home** (主控台) → 
  - `router.pushUrl({ url: 'pages/AcDetail' })` (空调详情页)
  - `router.pushUrl({ url: 'pages/Profile' })` (设置页面)
  - `router.clear(); router.pushUrl({ url: 'pages/Index' })` (退出登录)
- **AcDetail** (空调详情) → `router.back()` (返回首页)
- **Profile** (设置) → `router.back()` (返回首页)

## 修复的问题

### 1. Home 页面退出按钮
**问题**: 原使用 `router.back()` 无法返回登录页
**修复**: 改用 `router.clear(); router.pushUrl({ url: 'pages/Index' })`

### 2. Index 页面登录按钮
**问题**: 语法错误，缺少接口类型定义
**修复**: 已修正语法错误

### 3. 路由配置
**确认**: Profile 页面已正确添加到 main_pages.json

## 测试步骤
1. 启动应用 → 进入 Index 登录页
2. 输入 admin/123456 登录 → 跳转到 Home 页
3. 点击空调卡片 → 跳转到 AcDetail 页
4. 点击返回按钮 → 返回 Home 页
5. 点击右上角"设置"按钮 → 跳转到 Profile 页
6. 点击"返回主控台" → 返回 Home 页
7. 点击"退出"按钮 → 返回 Index 登录页

所有返回按钮现在应该都能正常工作！
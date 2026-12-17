# 同檐时光鸿蒙客户端

这是使用 ArkTS、ArkUI 和 Stage 模型实现的原生 HarmonyOS 客户端。原有的 `family-app` 继续作为历史跨端工程保留，新功能只在本工程迭代。

## 已实现

- 账号密码登录，访问令牌只保存在本机 Preferences。
- 家庭食谱列表、详情、创建、编辑、删除和家庭内共享。
- 保存抖音、小红书或其他来源链接与原作者，不抓取原平台视频。
- 用户拍摄照片，填写文字或按住说话，再保存到默认家庭相册。
- 网络失败时把照片和编辑后的文字保存为应用沙箱草稿，不保存原始语音。
- `2*2` 和 `2*4` 桌面卡片，通过 router 事件打开随手记。
- 无官方播放能力时在系统浏览器或原平台打开来源链接。

## 本地构建

工程使用 DevEco Studio 5.1、HarmonyOS 5.1 SDK（API 18），最低兼容 API 12。

```powershell
$env:DEVECO_SDK_HOME = 'D:\studysoft\DevEco Studio\sdk'
$env:JAVA_HOME = 'D:\studysoft\DevEco Studio\jbr'
& 'D:\studysoft\DevEco Studio\tools\hvigor\bin\hvigorw.bat' assembleHap `
  --mode module -p product=default -p module=entry@default `
  -p buildMode=debug --no-daemon
```

未配置签名时可以得到未签名 HAP，用于编译检查。安装到真机前，需要在 DevEco Studio 中配置应用签名和华为开发者证书。

## 发布前仍需完成

- 使用真实家庭账号在真机验证相机、系统语音识别、相册上传和桌面卡片唤起。
- 配置签名并生成可安装的签名 HAP。
- 抖音官方播放器需要开放平台提供的合法 `item_id` 与应用能力；当前版本尚未接入播放器，复制链接统一走原平台打开，不解析非官方视频直链。
- 生产环境必须使用 HTTPS；开发阶段也不应把令牌或账号密码写入源码。

## 后端接口

家庭食谱接口位于 `/api/v1/app/family-recipes`，由 `family-boot` 的 `familyrecipe` 模块提供。建表和旧表清理脚本在 `family-boot/sql`，均未由构建过程自动执行。

<template>
  <view class="page about-page">
    <view class="about-card about-card--brand">
      <view class="about-logo"><text>我</text></view>
      <text class="about-name">我们</text>
      <text class="about-version">版本 {{ version }}</text>
      <text class="about-slogan">一起发现，一起收藏，一起成长</text>
    </view>

    <view class="about-card">
      <text class="about-section-title">关于我们</text>
      <text class="about-desc">
        “我们”是一个由家人共同收藏、整理和分享的内容空间。育儿教育、餐桌灵感、视频链接、实用知识和家庭瞬间，都可以放进来，慢慢变成全家都能找到的共同积累。
      </text>
    </view>

    <view class="about-card">
      <text class="about-section-title">我们正在积累什么</text>
      <view class="about-tags">
        <text>家庭瞬间</text>
        <text>餐桌灵感</text>
        <text>育儿教育</text>
        <text>视频收藏</text>
        <text>成长笔记</text>
      </view>
    </view>
  </view>
</template>

<script lang="ts" setup>
definePage({
  name: "about",
  style: {
    navigationBarTitleText: "关于我们",
  },
});

const version = ref(import.meta.env.VITE_APP_VERSION || "1.0.0");
</script>

<style lang="scss" scoped>
.about-page {
  padding: 28rpx;
  background: #fff9f0;
}

.about-card {
  padding: 32rpx;
  margin-bottom: 24rpx;
  background: #fff;
  border: 2rpx solid #f2dfd0;
  border-radius: 28rpx;
}

.about-card--brand {
  display: flex;
  flex-direction: column;
  align-items: center;
  padding: 52rpx 32rpx;
}

.about-logo {
  display: flex;
  align-items: center;
  justify-content: center;
  width: 120rpx;
  height: 120rpx;
  margin-bottom: 22rpx;
  font-size: 54rpx;
  font-weight: 800;
  color: #fff;
  background: linear-gradient(145deg, #ff7a59, #ffb65c);
  border-radius: 32rpx;
}

.about-name,
.about-version,
.about-slogan,
.about-section-title,
.about-desc {
  display: block;
}

.about-name {
  font-size: 42rpx;
  font-weight: 800;
  color: #4a3768;
}

.about-version {
  margin-top: 8rpx;
  font-size: 22rpx;
  color: #98a2b3;
}

.about-slogan {
  margin-top: 22rpx;
  font-size: 26rpx;
  font-weight: 600;
  color: #e85f45;
}

.about-section-title {
  margin-bottom: 16rpx;
  font-size: 30rpx;
  font-weight: 700;
  color: #172033;
}

.about-desc {
  font-size: 25rpx;
  line-height: 1.8;
  color: #667085;
}

.about-tags {
  display: flex;
  flex-wrap: wrap;
  gap: 14rpx;
}

.about-tags text {
  padding: 12rpx 20rpx;
  font-size: 23rpx;
  color: #e85f45;
  background: #fff0e4;
  border-radius: 20rpx;
}
</style>
